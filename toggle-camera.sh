#!/usr/bin/env bash
set -uo pipefail

CAMERA_NAME='\_SB_.LNK1'
VIRTUAL_DEVICE="/dev/video35"
HUE="0.15"
SATURATION="1.2"
RESOLUTION="width=1920,height=1080"

CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/intel-webcam-toggle.conf"
LOG_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/intel-webcam-toggle.log"

if [ -r "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    . "$CONFIG_FILE"
fi

notify() {
    notify-send -u "$1" "Virtual Camera" "$2" || echo "$2"
}

if pkill -f "v4l2sink device=$VIRTUAL_DEVICE"; then
    notify normal "Camera is off"
    exit 0
fi

mkdir -p "$(dirname "$LOG_FILE")"

gst-launch-1.0 libcamerasrc camera-name="${CAMERA_NAME//\\/\\\\}" ! \
    videoconvert ! videobalance hue="$HUE" saturation="$SATURATION" ! \
    videoscale ! "video/x-raw,$RESOLUTION,format=YUY2" ! \
    v4l2sink device="$VIRTUAL_DEVICE" > "$LOG_FILE" 2>&1 &
pipeline=$!

sleep 2

if kill -0 "$pipeline" 2> /dev/null; then
    notify normal "Camera is on"
else
    notify critical "The camera could not start. Details: $LOG_FILE"
    exit 1
fi
