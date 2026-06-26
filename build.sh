#!/bin/bash
# =============================================================================
# Quartus Prime Lite 18.1 — image build helper
#
# Builds the quartus-lite:18.1 image from the Quartus installer tarball.
#
# Usage:
#   ./build.sh                       Look for the installer next to this script
#   ./build.sh /path/to/installer.tar  Use a specific installer path
#
# Download the installer (Quartus-lite-18.1.0.625-linux.tar, ~6.6 GB) from Intel;
# it is not shipped with this repo.
# =============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DEFAULT_TAR="Quartus-lite-18.1.0.625-linux.tar"
IMAGE_TAG="quartus-lite:18.1"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

log_info()    { echo -e "${CYAN}[quartus]${NC} $*"; }
log_success() { echo -e "${GREEN}[quartus]${NC} $*"; }
log_error()   { echo -e "${RED}[quartus] ERROR:${NC} $*"; }

# ---- resolve the installer path ----
# 1st argument, or the default tar next to this script.
TAR_PATH="${1:-${SCRIPT_DIR}/${DEFAULT_TAR}}"

if [ ! -f "${TAR_PATH}" ]; then
    log_error "Installer not found: ${TAR_PATH}"
    log_error "Download the Quartus Prime Lite 18.1 Linux tar from Intel, then either:"
    log_error "  - place it next to this script as ${DEFAULT_TAR}, or"
    log_error "  - pass its path: ./build.sh /path/to/installer.tar"
    exit 1
fi

# The Dockerfile bind-mounts the tar from the build context, so the build
# context is the directory holding the installer.
TAR_PATH="$(cd "$(dirname "${TAR_PATH}")" && pwd)/$(basename "${TAR_PATH}")"
TAR_DIR="$(dirname "${TAR_PATH}")"
TAR_NAME="$(basename "${TAR_PATH}")"

log_info "Building image: ${IMAGE_TAG}"
log_info "Installer:      ${TAR_PATH}"
log_info "First build is long (downloads + ~30 GB install with all device families + ModelSim)."
log_info "Ensure plenty of free disk."
echo ""

DOCKER_BUILDKIT=1 docker build \
    --network=host \
    --build-arg QUARTUS_TAR="${TAR_NAME}" \
    -t "${IMAGE_TAG}" \
    -f "${SCRIPT_DIR}/Dockerfile" \
    "${TAR_DIR}"

log_success "Image ${IMAGE_TAG} built. Run it with: ./run.sh"
