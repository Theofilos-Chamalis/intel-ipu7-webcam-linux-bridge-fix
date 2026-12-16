#!/usr/bin/env bash
set -euo pipefail

if [ "$EUID" -eq 0 ]; then
    echo "Please run this as your normal user, without sudo. It asks for your password when needed." >&2
    exit 1
fi

cd "$(dirname "${BASH_SOURCE[0]}")"

for file in toggle-camera.sh toggle-camera.conf; do
    if [ ! -f "$file" ]; then
        echo "$file is missing. Please clone the whole repository." >&2
        exit 1
    fi
done

echo "Installing packages..."
if [ -f /etc/arch-release ]; then
    sudo pacman -S --needed v4l2loopback-dkms v4l2loopback-utils gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad libcamera libnotify
elif [ -f /etc/debian_version ]; then
    sudo apt-get update
    sudo apt-get install -y v4l2loopback-dkms v4l2loopback-utils gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-libcamera libcamera-tools libnotify-bin
elif [ -f /etc/fedora-release ]; then
    if ! sudo dnf install -y v4l2loopback gstreamer1 gstreamer1-plugins-base gstreamer1-plugins-good gstreamer1-plugins-bad-free libcamera-tools libnotify; then
        echo "v4l2loopback comes from RPM Fusion. Enable it first: https://rpmfusion.org/Configuration" >&2
        exit 1
    fi
else
    echo "This distribution is not supported. Install v4l2loopback, GStreamer and libcamera yourself." >&2
    exit 1
fi

echo "Setting up the virtual camera..."
echo "v4l2loopback" | sudo tee /etc/modules-load.d/v4l2loopback.conf > /dev/null

sudo tee /etc/systemd/system/virtual-webcam.service > /dev/null << 'EOF'
[Unit]
Description=Create Virtual Webcam Device
After=multi-user.target

[Service]
Type=oneshot
ExecStartPre=/sbin/modprobe v4l2loopback
ExecStart=/usr/bin/v4l2loopback-ctl add -n "Virtual Hardware Camera" /dev/video35
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable virtual-webcam.service
if ! sudo systemctl start virtual-webcam.service; then
    echo "The virtual camera is not ready yet. It should appear after a reboot."
    echo "If it does not, check whether Secure Boot is blocking the v4l2loopback module."
fi

echo "Installing the camera toggle..."
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
applications_dir="$HOME/.local/share/applications"
toggle="$HOME/.local/bin/intel-webcam-toggle.sh"

install -Dm755 toggle-camera.sh "$toggle"
if [ ! -f "$config_dir/intel-webcam-toggle.conf" ]; then
    install -Dm644 toggle-camera.conf "$config_dir/intel-webcam-toggle.conf"
fi

mkdir -p "$applications_dir"
cat > "$applications_dir/intel-camera-toggle.desktop" << EOF
[Desktop Entry]
Version=1.0
Name=Hardware Camera Toggle
Comment=Turn the Intel hardware webcam on and off
Exec="$toggle"
Icon=camera-web
Terminal=false
Type=Application
Categories=Utility;AudioVideo;
EOF
update-desktop-database "$applications_dir" 2> /dev/null || true

echo "Done. Please reboot so the kernel module loads."
