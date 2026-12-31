# PSPBackOnline on Coolify

Gives a PSP internet over a USB cable, using [pspkit-usbnet](https://github.com/chriopter/pspkit-usbnet).

**The PSP must be plugged by USB into the server itself.** A cloud VPS cannot work.
If your server is remote, run the gateway on the PC next to the PSP instead.

## PSP setup (needs custom firmware)

1. Download [usbnet.prx](https://github.com/chriopter/pspkit-usbnet/releases/download/v1.0.0/usbnet.prx) into `ms0:/seplugins/`.
2. Enable it. On ARK, add to `ms0:/seplugins/PLUGINS.TXT`: `always, ms0:/seplugins/usbnet.prx, on`
3. Restart the PSP.

## Deploy

1. In Coolify, add this repo and choose the **Docker Compose** build pack (not Dockerfile).
2. Deploy, then plug the PSP into the server with a USB data cable.
3. On the PSP: Network Settings, Infrastructure Mode, New Connection, Scan, "Hi-Speed USB", Security: None, save.
4. Connect with "Hi-Speed USB". The logs show the PSP being found, and it gets 10.77.0.2.

## If it does not connect

| Log message | Fix |
|---|---|
| `libusb does not start` | The server has no USB bus, or `/dev/bus/usb` is not mounted. |
| `no PSP (054c:01c9) on USB` | Run `lsusb` on the server. Check the cable, the plugin, and that the PSP is connecting. |
| `without the usbnet interface` | `usbnet.prx` is not loaded on the PSP. |
| `another program is using` | Another gateway or program holds the PSP. Stop it. |
| `another pspkit-usbnetd is already running` | Stop the other copy (for example an old deployment). |

To force a DNS server, add `command: ["-v", "--dns", "1.1.1.1"]` to the compose service.

Note: with host networking, the PSP can reach services on the server's localhost (at 10.77.0.1).
