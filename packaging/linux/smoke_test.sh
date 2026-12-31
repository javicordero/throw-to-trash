#!/bin/bash
# Run as root in a clean Ubuntu 22.04: the AppImage must stay open on X11.
# Usage: smoke_test.sh path/to/ThrowToTrash.AppImage
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
# The relevant packages of the AppImage catalog test (AppImage/appimage.github.io,
# test.yml). Deliberately no libxkbcommon-x11.
apt-get install -y -qq xvfb xauth icewm libasound2 libgl1-mesa-dri libgl1-mesa-dev \
    libosmesa6 libvulkan1 mesa-vulkan-drivers libsdl2-2.0-0 >/dev/null
status=0
# The inner shell starts a window manager, as the catalog does.
# shellcheck disable=SC2016
xvfb-run -a bash -c 'icewm >/dev/null 2>&1 & sleep 2
    exec timeout 20 "$0" --appimage-extract-and-run' "$(readlink -f "$1")" || status=$?
[[ $status == 124 ]] || { echo "AppImage exited early with status $status" >&2; exit 1; }
echo "AppImage still running after 20 seconds"
