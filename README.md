# Quartus Prime Lite 18.1 — Dockerized

🇧🇷 [Versão em português](README.pt-BR.md)

Run **Intel Quartus Prime Lite 18.1** (FPGA design software) inside Docker — GUI,
simulator, and USB programmer included — without installing anything on your machine
besides Docker.

## What's included

- **Quartus Prime Lite** — synthesis, place & route, timing, and the Programmer
- **All device families** — Arria II, Cyclone IV / V / 10 LP, MAX V / 10
- **ModelSim-Intel FPGA Starter Edition** — HDL simulator (works with NativeLink)
- **USB-Blaster passthrough** — program a real board over USB
- **Shared `projects/` folder** — your files stay on the host

## Requirements

- **Linux** with an **X11** desktop (the GUI is shown over X11; XWayland is fine)
- **Docker** (BuildKit is enabled automatically by the build script)
- **x86-64** machine (the 32-bit ModelSim won't run on ARM)
- **~30 GB** free disk for the installed image
- The **Quartus installer tar** (`Quartus-lite-18.1.0.625-linux.tar`, ~6.6 GB). It is not
  shipped with this repo — download it from
  [Intel's Quartus 18.1 archive](https://www.altera.com/downloads/fpga-development-tools/quartus-prime-lite-edition-design-software-version-18-1-linux).

## Usage

**1. Build the image (one time):**

```bash
./build.sh                       # installer sitting next to the script
./build.sh /path/to/installer.tar  # or point to where you downloaded it
```

The first build is long (~30 GB install). Rebuilds are fast.

**2. Run Quartus:**

```bash
./run.sh                  # launch the GUI
./run.sh shell            # open a shell instead
./run.sh /path/projects   # use a custom projects folder
```

Your designs live in **`./projects`** (mounted at `/root/projects` in the container) and
persist on the host. `run.sh` sets up the GUI (X11), USB-Blaster access, and the project
mount for you. Plug in your board **before** running if you want to program it.

## What the Docker image does

The Dockerfile turns a bare Ubuntu 18.04 into a working Quartus host:

- installs the X11 GUI libraries and 32-bit libraries ModelSim needs
- adds back **`libpng12`** (dropped in Ubuntu 18.04, still needed by ModelSim)
- runs Quartus's unattended installer (Quartus + all devices + ModelSim)
- fixes the broken ModelSim **`vco`** launcher script
- compiles **FreeType 2.4.12** (32-bit) so ModelSim and NativeLink don't crash
- sets the environment so `quartus` and `vsim` just work

The result is the image `quartus-lite:18.1`.

## Notes

Quartus Prime Lite is free and needs no license for the supported devices. This is an
unofficial convenience wrapper; Quartus, ModelSim, and the installer belong to Intel and
follow Intel's license terms.

Found a bug or need help? Open a GitHub issue with details about what went wrong and
your setup (OS, Docker version, etc).
</content>
