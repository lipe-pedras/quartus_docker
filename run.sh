#!/bin/bash
# =============================================================================
# Quartus Prime Lite 18.1 — run helper
#
# Starts the container with X11 forwarding (GUI), USB passthrough for
# USB-Blaster programming, and a bind-mounted host projects directory.
#
# Usage:
#   ./run.sh                 Launch the Quartus GUI
#   ./run.sh shell           Open a bash shell instead of the GUI
#   ./run.sh /path/projects  Use a custom host projects dir, launch GUI
#   ./run.sh /path/projects shell
#
# The default projects dir is ./projects next to this script.
# =============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_TAG="quartus-lite:18.1"
CONTAINER_NAME="quartus_lite"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

log_info()    { echo -e "${CYAN}[quartus]${NC} $*"; }
log_success() { echo -e "${GREEN}[quartus]${NC} $*"; }
log_error()   { echo -e "${RED}[quartus] ERROR:${NC} $*"; }

# ---- argument parsing ----
PROJECTS_DIR="${SCRIPT_DIR}/projects"
APP_CMD="quartus"

for arg in "$@"; do
    case "$arg" in
        shell|bash) APP_CMD="bash" ;;
        *)
            if [ -d "$arg" ]; then
                PROJECTS_DIR="$(cd "$arg" && pwd)"
            else
                log_error "Unknown argument or missing directory: $arg"
                exit 1
            fi
            ;;
    esac
done

# ---- checks ----
if ! docker image inspect "${IMAGE_TAG}" &>/dev/null; then
    log_error "Image ${IMAGE_TAG} not found. Run: ./build.sh"
    exit 1
fi

mkdir -p "${PROJECTS_DIR}"
docker rm -f "${CONTAINER_NAME}" &>/dev/null || true
xhost +local:root 2>/dev/null || true

XAUTH="${XAUTHORITY:-$HOME/.Xauthority}"

# ---- USB passthrough (USB-Blaster) ----
usb_flags=()
[ -d /dev/bus/usb ] && usb_flags+=(--device=/dev/bus/usb:/dev/bus/usb)
usb_flags+=(--device-cgroup-rule='c 189:* rmw')

tty_flag="-i"
[ -t 0 ] && tty_flag="-it"

log_info "Image:        ${IMAGE_TAG}"
log_info "Projects dir: ${PROJECTS_DIR} → /root/projects"
log_info "Command:      ${APP_CMD}"
echo ""

# shellcheck disable=SC2086
docker run ${tty_flag} --rm \
    --name="${CONTAINER_NAME}" \
    --env="DISPLAY=${DISPLAY}" \
    --env="QT_X11_NO_MITSHM=1" \
    --net=host \
    --privileged \
    --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
    --volume="${XAUTH}:/root/.Xauthority:rw" \
    --volume="${PROJECTS_DIR}:/root/projects:rw" \
    "${usb_flags[@]}" \
    "${IMAGE_TAG}" \
    ${APP_CMD}
