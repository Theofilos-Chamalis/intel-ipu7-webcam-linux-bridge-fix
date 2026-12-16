#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
work="$(mktemp -d)"
trap 'pkill -f "v4l2sink device=/dev/video35" || true; rm -rf "$work"' EXIT

export HOME="$work/home" XDG_CONFIG_HOME="$work/config" XDG_STATE_HOME="$work/state"
export PATH="$work/bin:$PATH" WORK="$work"
mkdir -p "$HOME" "$XDG_CONFIG_HOME" "$work/bin"

cat > "$work/bin/notify-send" << 'EOF'
#!/usr/bin/env bash
echo "${*: -1}" > "$WORK/message"
EOF
cat > "$work/bin/gst-launch-1.0" << 'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$WORK/arguments"
[ -e "$WORK/broken" ] && { echo "no camera"; exit 1; }
while sleep 1; do :; done
EOF
chmod +x "$work/bin/"*

expect() {
    grep -qF -- "$2" "$1" || { echo "FAIL: expected '$2' in:"; cat "$1"; exit 1; }
    echo "ok: $2"
}

./toggle-camera.sh
expect "$work/message" "Camera is on"
expect "$work/arguments" 'camera-name=\\_SB_.LNK1'
expect "$work/arguments" "video/x-raw,width=1920,height=1080,format=YUY2"

./toggle-camera.sh
expect "$work/message" "Camera is off"

cat > "$XDG_CONFIG_HOME/intel-webcam-toggle.conf" << 'EOF'
CAMERA_NAME='\_SB_.PC00.LNK0'
HUE="0.3"
EOF
./toggle-camera.sh
expect "$work/arguments" 'camera-name=\\_SB_.PC00.LNK0'
expect "$work/arguments" "hue=0.3"
./toggle-camera.sh

touch "$work/broken"
if ./toggle-camera.sh; then
    echo "FAIL: a camera that cannot start must return an error"
    exit 1
fi
expect "$work/message" "could not start"
expect "$work/state/intel-webcam-toggle.log" "no camera"

echo "All checks passed."
