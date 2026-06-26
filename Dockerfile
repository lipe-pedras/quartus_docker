# syntax=docker/dockerfile:1
# =============================================================================
# Quartus Prime Lite 18.1 — Ubuntu 18.04
#
# Containerized Intel Quartus Prime Lite 18.1 FPGA toolchain, including:
#   - Quartus Prime Lite (synthesis, place & route, programmer)
#   - All device families (Arria II, Cyclone IV/V/10 LP, MAX V/10)
#   - ModelSim-Intel FPGA Starter Edition (32-bit HDL simulator)
#
# The 6.6 GB installer tar lives in the build context and is bind-mounted
# during install (never baked into an image layer).
#
# Build:  ./build.sh
# Run:    ./run.sh
# =============================================================================
FROM ubuntu:18.04

ARG DEBIAN_FRONTEND=noninteractive
ARG QUARTUS_VERSION=18.1
ARG QUARTUS_TAR=Quartus-lite-18.1.0.625-linux.tar

ENV INSTALL_DIR=/opt/intelFPGA_lite/${QUARTUS_VERSION}

# ---------- system dependencies (amd64 GUI + i386 ModelSim) ----------
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        libfontconfig1 libsm6 libxrender1 libxrandr2 libxi6 \
        libxfixes3 libxcursor1 libxinerama1 libglib2.0-0 libdbus-1-3 \
        libfreetype6 libxext6 libxtst6 libxft2 libx11-6 \
        libc6:i386 libstdc++6:i386 libx11-6:i386 libxext6:i386 \
        libxft2:i386 libncurses5:i386 zlib1g:i386 \
        build-essential ca-certificates wget xterm usbutils locales && \
    rm -rf /var/lib/apt/lists/*

# ---------- libpng12 shim (dropped in 18.04, needed by ModelSim vsim) ----------
RUN cd /tmp && \
    PNG_BASE=http://archive.ubuntu.com/ubuntu/pool/main/libp/libpng/ && \
    PNG_DEB=libpng12-0_1.2.54-1ubuntu1.1 && \
    wget -q ${PNG_BASE}${PNG_DEB}_amd64.deb && \
    wget -q ${PNG_BASE}${PNG_DEB}_i386.deb && \
    dpkg -i ${PNG_DEB}_amd64.deb ${PNG_DEB}_i386.deb && \
    rm -f /tmp/${PNG_DEB}_*.deb

# ---------- unattended install (Quartus + all .qdz + ModelSim + Help) ----------
RUN --mount=type=bind,source=${QUARTUS_TAR},target=/tmp/q.tar \
    mkdir -p /tmp/quartus-installer && \
    tar -xf /tmp/q.tar -C /tmp/quartus-installer && \
    /tmp/quartus-installer/setup.sh \
        --mode unattended \
        --installdir ${INSTALL_DIR} \
        --accept_eula 1 && \
    rm -rf /tmp/quartus-installer /root/.altera.quartus

# ---------- ModelSim ASE platform fix ----------
# The 18.1 `vco` launcher maps modern glibc to a non-existent linux_rh60
# binary; rewrite every linux_rh* selection to the bundled 32-bit `linux`.
RUN sed -i 's/linux_rh[0-9]*/linux/g' ${INSTALL_DIR}/modelsim_ase/vco

# =============================================================================
# ModelSim runtime fixes (appended after the install so the cached install
# layer above is reused on rebuilds).
# =============================================================================

# ---------- locale (silences qenv.sh setlocale warning) ----------
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8

# ---------- extra 32-bit libs + multilib compiler for ModelSim ----------
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        gcc-multilib \
        libfreetype6:i386 libfontconfig1:i386 libxrender1:i386 \
        libsm6:i386 libice6:i386 libxt6:i386 libexpat1:i386 && \
    rm -rf /var/lib/apt/lists/*

# ---------- freetype 2.4.12 (32-bit) for ModelSim ----------
# ModelSim ASE's bundled fontconfig expects an old freetype; Ubuntu 18.04 ships
# 2.8, whose symbol changes crash the 32-bit vsim/vlm process
# (** Fatal: Read failure in vlm process). Build the old freetype 2.4.12 (32-bit)
# and make ModelSim use it via two paths:
#   1. lib32/ + vco LD_LIBRARY_PATH  -> covers the `vsim`/`vco` launcher.
#   2. overwrite the *system* i386 libfreetype -> covers Quartus NativeLink, which
#      launches `modelsim_ase/linuxaloem/vsim` DIRECTLY (no vco, no env), where
#      `vish` resolves libfreetype.so.6 by SONAME from /usr/lib/i386-linux-gnu.
#      We overwrite the dpkg-owned versioned .so files in place (not just the
#      symlink) so a later `ldconfig` trigger (e.g. any apt install) can't revert.
RUN cd /tmp && \
    wget -q https://download.savannah.gnu.org/releases/freetype/freetype-old/freetype-2.4.12.tar.bz2 && \
    tar xf freetype-2.4.12.tar.bz2 && \
    cd freetype-2.4.12 && \
    ./configure --build=i686-pc-linux-gnu CFLAGS=-m32 CXXFLAGS=-m32 LDFLAGS=-m32 && \
    make -j"$(nproc)" && \
    mkdir -p ${INSTALL_DIR}/modelsim_ase/lib32 && \
    cp objs/.libs/libfreetype.so* ${INSTALL_DIR}/modelsim_ase/lib32/ && \
    for f in /usr/lib/i386-linux-gnu/libfreetype.so.6.*; do \
        if [ -f "$f" ] && [ ! -L "$f" ]; then cp -f objs/.libs/libfreetype.so.6.10.1 "$f"; fi; \
    done && \
    cd /tmp && rm -rf freetype-2.4.12 freetype-2.4.12.tar.bz2

# Point ModelSim's `vco` launcher at the old freetype too (propagates to children).
RUN sed -i "1a export LD_LIBRARY_PATH=${INSTALL_DIR}/modelsim_ase/lib32:\${LD_LIBRARY_PATH}" \
    ${INSTALL_DIR}/modelsim_ase/vco

# ---------- environment ----------
ENV QUARTUS_ROOTDIR=${INSTALL_DIR}/quartus \
    QSYS_ROOTDIR=${INSTALL_DIR}/quartus/sopc_builder/bin \
    PATH=${INSTALL_DIR}/quartus/bin:${INSTALL_DIR}/quartus/sopc_builder/bin:${INSTALL_DIR}/modelsim_ase/bin:${PATH}

WORKDIR /root/projects

CMD ["bash"]
