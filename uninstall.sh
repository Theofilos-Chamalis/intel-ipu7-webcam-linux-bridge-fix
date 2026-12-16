#!/usr/bin/env bash
set -euo pipefail

if [ "$EUID" -eq 0 ]; then
    echo "Please run this as your normal user, without sudo. It asks for your password when needed." >&2
    exit 1
fi

pkill -f "v4l2sink device=/dev/video35" || true

sudo systemctl disable --now virtual-webcam.service 2> /dev/null || true
sudo rm -f /etc/systemd/system/virtual-webcam.service /etc/modules-load.d/v4l2loopback.conf
sudo systemctl daemon-reload

rm -f "$HOME/.local/bin/intel-webcam-toggle.sh" \
    "$HOME/.local/share/applications/intel-camera-toggle.desktop" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/intel-webcam-toggle.conf" \
    "${XDG_STATE_HOME:-$HOME/.local/state}/intel-webcam-toggle.log"

echo "Removed. The installed packages were left in place, and the virtual camera is gone after a reboot."
