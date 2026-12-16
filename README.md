# Intel IPU Webcam Linux Bridge

[![Check](https://github.com/Theofilos-Chamalis/intel-ipu7-webcam-linux-bridge-fix/actions/workflows/check.yml/badge.svg)](https://github.com/Theofilos-Chamalis/intel-ipu7-webcam-linux-bridge-fix/actions/workflows/check.yml)

Makes the built-in Intel MIPI webcam (IPU6 / IPU7) of recent laptops work in Zoom, Microsoft Teams, Discord, Slack and browsers on Linux.

## Why it is needed

Laptops such as the Dell XPS, Dell Pro and ThinkPad with Core Ultra processors don't use a USB webcam. The sensor is wired to the processor through Intel's Image Processing Unit (IPU). `libcamera` can read it, but many apps only understand regular video devices such as `/dev/video0`, so they show a black screen.

This project adds a virtual webcam and a desktop shortcut that turns it on and off:

```mermaid
flowchart LR
    A[Intel camera] --> B[libcamera] --> C[GStreamer<br>color and scaling] --> D["/dev/video35<br>virtual webcam"] --> E[Zoom, Teams, browser]
```

The camera only runs while the toggle is on, which saves battery and protects your privacy.

## Requirements

| | |
|---|---|
| **Processor** | Intel Meteor Lake (Core Ultra Series 1) or Lunar Lake (Core Ultra Series 2) |
| **Linux kernel** | 6.17 or newer, for the IPU7 drivers |
| **libcamera** | 0.6.0 or newer, for software image processing |
| **Distribution** | Arch or Manjaro, Ubuntu 24.04 or newer, Fedora 41 or newer with [RPM Fusion](https://rpmfusion.org/Configuration) |
| **Tested on** | Dell Pro 14 with the OmniVision ov08x40 sensor |

> [!WARNING]
> With Secure Boot on, the kernel blocks the unsigned `v4l2loopback` module. Turn Secure Boot off, or sign the module for your kernel.

## Install

```bash
git clone https://github.com/Theofilos-Chamalis/intel-ipu7-webcam-linux-bridge-fix
cd intel-ipu7-webcam-linux-bridge-fix
./install.sh
```

Run it without `sudo`. It asks for your password when it needs it. Then reboot.

## Use

1. Open **Hardware Camera Toggle** from your application menu. A notification says the camera is on.
2. Choose **Virtual Hardware Camera** in the video settings of your app.
3. Open the toggle again after the call to turn the camera off.

## Adjust the picture

Settings live in `~/.config/intel-webcam-toggle.conf`, and reinstalling keeps them. Remove the `#` in front of a line to change it, then turn the camera off and on.

| Setting | Default | What it does |
|---|---|---|
| `HUE` | `0.15` | Corrects a green picture, from `-1` to `1` |
| `SATURATION` | `1.2` | Color strength, from `0` to `2` |
| `RESOLUTION` | `width=1920,height=1080` | Output size |
| `CAMERA_NAME` | `\_SB_.LNK1` | Which camera to use |

## Troubleshooting

**The toggle says the camera could not start**

Your camera probably has a different name:

1. Run `cam -l`.
2. Copy the name of the internal camera, such as `\_SB_.PC00.LNK0`.
3. Set it in `~/.config/intel-webcam-toggle.conf`, in single quotes: `CAMERA_NAME='\_SB_.PC00.LNK0'`

The full error is in `~/.local/state/intel-webcam-toggle.log`.

**Virtual Hardware Camera is not in the list**

Run `systemctl status virtual-webcam`. If the module could not load, check Secure Boot.

**The picture is green or dull**

Change `HUE` first, then `SATURATION`. Sensors without a calibration file often look green.

## Uninstall

```bash
./uninstall.sh
```

## Updating from an older version

Run `git pull` and `./install.sh` again. If you had edited `~/.local/bin/intel-webcam-toggle.sh`, move your values to the settings file. Write `CAMERA_NAME` with single backslashes now.

## License

[MIT](LICENSE)
