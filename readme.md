# PSPBackOnline

Get a PSP online over a USB cable instead of Wi-Fi. This repo packages the gateway from [pspkit-usbnet](https://github.com/chriopter/pspkit-usbnet) (v1.0.0) for Docker and Coolify.

```
PSP (usbnet.prx) ──USB cable──> your computer (pspkit-usbnetd) ──> internet
```

## What you need

- A PSP with custom firmware (such as ARK)
- A USB **data** cable (charge-only cables do not work)
- A computer or home server with internet, **physically next to the PSP**

A cloud VPS will not work, because you cannot plug a PSP into it.

## Step 1: Set up the PSP (once)

1. Download [usbnet.prx](https://github.com/chriopter/pspkit-usbnet/releases/download/v1.0.0/usbnet.prx).
2. Copy it to the `seplugins` folder on the memory stick (on a PSP Go's internal storage, use `ef0:` instead of `ms0:`).
3. Enable it. On ARK, add this line to `seplugins/PLUGINS.TXT`:
   ```
   always, ms0:/seplugins/usbnet.prx, on
   ```
4. Restart the PSP.

## Step 2: Run the gateway

Pick **one** option. Run only one gateway per machine.

### Option A: Coolify (Linux server)

1. In Coolify, create a new resource from this Git repository, branch `main`.
2. Set **Build Pack** to `Docker Compose`.
3. Set **Base Directory** to `/`.
4. Set **Docker Compose Location** to `/docker-compose.yml`. Coolify's default ends in `.yaml`, so you must change it.
5. Save, then deploy. No domain or port is needed.
6. Open the logs to confirm it is running and waiting for the PSP.

### Option B: Docker Compose (Linux)

```bash
git clone https://github.com/AhmadTchnology/pspbackonline-coolify
cd pspbackonline-coolify
docker compose up -d --build
docker compose logs -f
```

To stop it: `docker compose down`

### Option C: Plain Docker (Linux)

Inside the cloned folder:

```bash
docker build -t psp-usbnet .
docker run -d --name psp-usbnet --restart unless-stopped \
  --network host \
  -v /dev/bus/usb:/dev/bus/usb \
  --device-cgroup-rule 'c 189:* rmw' \
  psp-usbnet
docker logs -f psp-usbnet
```

Docker Desktop on Windows and macOS does not pass USB through like this. Use Option D there.

### Option D: Without Docker

Run the command for your system, keep the window open, then plug in the PSP.

**Windows** (Command Prompt). Accept the driver installation if asked.
```bat
curl.exe -fL https://github.com/chriopter/pspkit-usbnet/releases/download/v1.0.0/pspkit-usbnetd-windows-x86_64.exe -o pspkit-usbnetd.exe && pspkit-usbnetd.exe
```

**macOS** (Terminal). If macOS blocks it, allow it under System Settings, Privacy & Security.
```bash
curl -fL https://github.com/chriopter/pspkit-usbnet/releases/download/v1.0.0/pspkit-usbnetd-macos -o pspkit-usbnetd && chmod +x pspkit-usbnetd && ./pspkit-usbnetd
```

**Linux, Intel/AMD** (for ARM64, replace `x86_64` with `aarch64`)
```bash
curl -fL https://github.com/chriopter/pspkit-usbnet/releases/download/v1.0.0/pspkit-usbnetd-linux-x86_64 -o pspkit-usbnetd && chmod +x pspkit-usbnetd && sudo ./pspkit-usbnetd
```

## Step 3: Connect the PSP

1. Plug the PSP into the machine running the gateway.
2. On the PSP, go to **Settings → Network Settings → Infrastructure Mode → New Connection**.
3. Choose **Scan**, select **Hi-Speed USB**, set security to **None**, and save.
4. Connect using that entry, or run **Test Connection**.

The PSP gets the address `10.77.0.2`. Games and apps can now use this connection like Wi-Fi. Games whose official servers have shut down also need a replacement server service; this gateway only provides the internet connection.

## Options

To change the DNS server, add this under the service in `docker-compose.yml` and redeploy:

```yaml
    command: ["-v", "--dns", "1.1.1.1"]
```

Use `"-v", "-v"` to log every network frame. Do not use `--help` as the command: it exits at once and the container restarts forever.

## Troubleshooting

| Problem | Fix |
|---|---|
| Coolify cannot find the compose file | Set Docker Compose Location to `/docker-compose.yml`. |
| Container keeps restarting | Read the logs. Check the command is not `--help`. |
| `libusb does not start` | The machine has no USB bus, or `/dev/bus/usb` is not mounted. |
| `no PSP (054c:01c9) on USB` | Check the cable and plugin, then start the connection on the PSP. On Linux, check `lsusb`. |
| `without the usbnet interface` | `usbnet.prx` is not loaded. Recheck Step 1. |
| `PSP present, but no access` | Run with `sudo`, or check the USB settings in the compose file. |
| `another program is using` or `already running` | Stop the other gateway or USB program. |
| `Hi-Speed USB` does not appear in Scan | Check the plugin is enabled and the gateway is running, then restart the PSP. |

## Security

With host networking, a connected PSP can reach services running on the host's localhost (at `10.77.0.1`). Only connect PSPs you trust.

## Credits

The gateway and PSP plugin are [pspkit-usbnet](https://github.com/chriopter/pspkit-usbnet) by chriopter (MIT).
