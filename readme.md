# pspbackonline-coolify
## PSPOver USB Internet Sharing on Coolify

A containerized solution for getting your PlayStation Portable (PSP) online through its USB cable, running on the Coolify self-hosted platform.

**⚠️ IMPORTANT: This requires physical PSP hardware and USB connection to your Coolify server.**

---

## 📖 Table of Contents

1. [Project Overview](#project-overview)
2. [Prerequisites](#prerequisites)
3. [Quick Start](#quick-start)
4. [Deployment to Coolify](#deployment-to-coolify)
5. [USB Device Passthrough Configuration](#usb-device-passthrough-configuration)
6. [PSP Setup Instructions](#psp-setup-instructions)
7. [Daemon Options](#daemon-options)
8. [Troubleshooting](#troubleshooting)
9. [Repository Structure](#repository-structure)
10. [License](#license)

---

## 📝 Project Overview

This project containerizes **pspkit-usbnetd**, the official PC-side gateway daemon that provides Ethernet over the PSP's USB cable. Originally developed by chriopter (https://github.com/chriopter/pspkit-usbnet), this daemon shares your computer's internet connection with a PSP over the USB cable.

**What it does:**
- Shares host internet with PSP over USB cable
- PSP sees itself connected via Wi-Fi at IP 10.77.0.2
- Acts as a gateway with NAT (like a home router)
- One gateway serves up to four PSPs, each on its own cable
- No Wi-Fi, no router settings, no WPA2 trouble required

**Use case:** Deploy this on your Coolify server, connect a PSP via USB, and get your PSP online using your server's internet connection.

---

## 🛡️ Prerequisites

### Hardware
- ✅ **PSP** with custom firmware (PRO, ME, ARK-4, or ARK-5)
- ✅ **USB cable** (data transfer, not just charging)
- ✅ **Coolify server** (Debian-based, with SSH access)
- ✅ **USB port** on the Coolify server host

### Software
- ✅ **Coolify** installed and running (self-hosted)
- ✅ **Git** access to this repository
- ✅ **SSH** access to Coolify server (for troubleshooting)

### PSP Firmware Requirements
- **PRO**, **ME**, **ARK-4**, or **ARK-5** custom firmware
- Official firmware versions (6.60, 6.61, 6.62, 6.63) may require plugins
- PSP-1000, PSP-2000, PSP-3000, PSP-Go, and PSP Street (E1000) are supported
- "Hi-Speed USB" connection must be creatable in Network Settings

---

## 🚀 Quick Start

If you just want to get this running quickly:

### 1. Deploy to Coolify
```bash
# In Coolify dashboard:
# New → GitHub Repository
# URL: https://github.com/AhmadTchnology/pspbackonline-coolify
# Build pack: Dockerfile
```

### 2. Configure USB Passthrough
In Coolify → Your Application → General → Custom Docker Options, add:
```
--device=/dev/bus/usb -v /dev/bus/usb:/dev/bus/usb
```
**OR** (simpler, less secure):
```
--privileged
```

### 3. Connect PSP
1. Physically connect PSP via USB to Coolify server
2. On PSP: Network Settings → Infrastructure Mode → New → "Hi-Speed USB" → Save
3. Wait 10-15 seconds
4. PSP should now have internet via USB

### 4. Verify
- Check Coolify deployment logs for "PSP connected! IP: 10.77.0.2"
- Browse on PSP - should use server's internet connection

---

## 📦 Deployment to Coolify

### Method 1: GitHub Repository (Recommended)

1. **In Coolify Dashboard:**
   - Go to Projects → Your Project → **+ New**
   - Select **GitHub Repository**
   - URL: `https://github.com/AhmadTchnology/pspbackonline-coolify`
   - Build pack: `Dockerfile`
   - Click **Check repository**

2. **Configure Build Settings:**
   - Base directory: `/` (root)
   - Dockerfile path: `Dockerfile` (auto-detected)
   - Ports exposes: `2006` (required by Coolify, but not functionally used)

3. **Configure USB Passthrough (CRITICAL):**
   - Go to your new application
   - Navigation: **General** tab → **Custom Docker Options**
   - Enter one of:
     ```
     --device=/dev/bus/usb -v /dev/bus/usb:/dev/bus/usb
     ```
     OR
     ```
     --privileged
     ```
   - Click **Save**

4. **Deploy:**
   - Click **Redeploy** or **Deploy**
   - Wait for build to complete (includes `curl` download)
   - Check deployment logs

### Method 2: Docker Compose Empty

1. **In Coolify:**
   - New → Docker Compose Empty
   - Paste contents of `docker-compose.yml` from this repo
   - Select server and environment

2. **Add USB Configuration:**
   - In the service section, add:
     ```yaml
     devices:
       - /dev/bus/usb:/dev/bus/usb
     ```
   - Or: `privileged: true`

3. **Deploy and follow same PSP setup steps**

---

## 🔧 USB Device Passthrough Configuration

### Why USB Passthrough is Required

The `pspkit-usbnetd` daemon communicates with the PSP over the host's USB bus. Without passing through USB devices from the host to the container, the daemon cannot:

- Detect the PSP
- Establish the USB connection
- Share internet connectivity

### Coolify Configuration Options

#### **Option A: Specific USB Bus Access (Recommended)**

**In Coolify → Application → General → Custom Docker Options:**
```
--device=/dev/bus/usb -v /dev/bus/usb:/dev/bus/usb
```

**What this does:**
- Maps the host's `/dev/bus/usb/` directory into the container
- Allows the container to detect and access USB devices on the host
- Targeted access (doesn't give full root permissions)

**Verify on host server:**
```bash
ssh your-coolify-server-ip
ls /dev/bus/usb/
# Should show: 001 002 (or similar device numbers)
```

---

#### **Option B: Privileged Mode (Simpler, Less Secure)**

**In Coolify → Application → General → Custom Docker Options:**
```
--privileged
```

**What this does:**
- Runs the container in fully privileged mode
- Gives the container access to all host devices
- Simpler but weaker container isolation

**Use when:** Option A doesn't work, or you're testing/learning

---

#### **Option C: Specific USB Device Path (Safest)**

**First find your device path on the host:**
```bash
ls /dev/bus/usb/
# Example output: 001 002
# Then use:
--device=/dev/bus/usb/001/002:/dev/bus/usb/001/002
```

**In Coolify → Application → General → Custom Docker Options:**
```
--device=/dev/bus/usb/001/002:/dev/bus/usb/001/002
```

**Advantages:** Most secure - only gives access to one specific USB device  
**Disadvantages:** Must know the exact devpath; may change if device is replugged

---

## � PSP Setup Instructions

### PSP Network Configuration

After deploying the container and configuring USB passthrough:

### Step 1: Physical Connection
1. Connect PSP to Coolify server via USB cable
2. Ensure cable supports data transfer (not charge-only)

### Step 2: PSP Network Settings
1. Turn on PSP
2. Go to **Settings** → **Network Settings**
3. Select **Infrastructure Mode**
4. Choose **New Connection**
5. The PSP will scan for available connections
6. Select **"Hi-Speed USB"** from the list
7. **Security:** Set to **None**
8. Save the connection

### Step 3: Wait for Connection
1. The PSP will attempt to connect via USB
2. IP address assigned: **10.77.0.2** (with /24 subnet)
   - Router: 10.77.0.1 (your Coolify server)
   - DNS: 10.77.0.1 (or configured DNS)
3. Wait 10-15 seconds for connection to establish

### Step 4: Verify Connection
- PSP should show "Connected" status
- Internet should work in XMB, browser, homebrew, and games
- Check Coolify container logs for confirmation

### PSP Firmware Notes
- **PRO/ME/ARK-4/ARK-5** firmware required for full functionality
- If PSP-Street (E1000) without Wi-Fi: May need official firmware clean reinstall + ARK-5
- "Hold START at power-on to start without plugins" if plugin issues occur
- One gateway serves up to 4 PSPs, each on its own USB cable
- PSPs on different cables do not see each other

---

## 🎛️ Daemon Options

The `pspkit-usbnetd` daemon supports the following options (see `pspkit-usbnetd-options.md` for details):

### Primary Options

| Option | Description | Example |
|--------|-------------|---------|
| **-v, --verbose** | Show event log instead of connection steps | `pspkit-usbnetd -v` |
| | **Twice** (`-v -v`): shows every frame | `pspkit-usbnetd -v -v` |
| **--dns IP** | Set nameserver for PSP DNS queries | `--dns 8.8.8.8` |
| | Default: `1.1.1.1` (Cloudflare) | `--dns 8.8.8.8 --dns 1.1.1.1` |
| **--stats** | Print data totals every 10s | `pspkit-usbnetd --stats` |
| **--ping** | Test connectivity: ARP + 5 ICMP pings | `pspkit-usbnetd --ping` |
| **-h, --help** | Show help text | `pspkit-usbnetd -h` |
| **-V, --version** | Show version | `pspkit-usbnetd -V` |

### Usage Examples

**Basic run (default):**
```bash
pspkit-usbnetd
# Waits for PSP, shares internet
```

**Verbose mode (debug):**
```bash
pspkit-usbnetd -v
# Shows event log for troubleshooting
```

**Custom DNS (fix browsing):**
```bash
pspkit-usbnetd --dns 8.8.8.8
# Use Google DNS if default 10.77.0.1 doesn't work
```

**Connectivity test:**
```bash
pspkit-usbnetd --ping
# ARP for 10.77.0.2, then 5 echoes from 10.77.0.1
# Shows round-trip times
```

**Full debug:**
```bash
pspkit-usbnetd -v --dns 8.8.8.8 --stats
# Verbose + custom DNS + statistics
```

### Modifying Options in Coolify

The Dockerfile sets `ENTRYPOINT ["/usr/local/bin/pspkit-usbnetd"]` with `CMD ["--help"]` by default.

**To modify options:**
1. **Edit Dockerfile** - Change the CMD line
   ```dockerfile
   # Change from:
   CMD ["--help"]
   # To:
   CMD ["--dns", "8.8.8.8"]
   # Or: CMD ["--ping"] (testing only)
   ```

2. **Or via Coolify Custom Docker Options** (may conflict with entrypoint):
   - Add options in Coolify UI, but note that Coolify manages the entrypoint
   - Best to modify the Dockerfile for persistent changes

3. **Or rebuild image** after modifying:
   ```bash
   # Git push triggers new build
   git push origin main
   ```

---

## 🔧 Troubleshooting

### Container Keeps Restarting

**Most Likely Causes and Fixes:**

1. **Health Check Failure (Most Common)**
   - **Problem**: Coolify health check expects HTTP endpoint; pspkit-usbnetd has none
   - **Fix**: Disable health check
     - Coolify → Your App → General → Health Check → Set to NONE/Disabled
     - Save → Redeploy

2. **No PSP Connected**
   - **Problem**: Daemon "waits for the PSP and finds it after every power cycle"
   - **Fix**: Connect PSP via USB and wait 10-15 seconds
   - Ensure PSP has "Hi-Speed USB" connection in Infrastructure Mode

3. **USB Passthrough Not Working**
   - **Problem**: Container can't access `/dev/bus/usb/`
   - **Fix**: Verify `--device` or `--privileged` is set in Coolify Custom Docker Options
   - Redeploy after configuring

4. **Permission Denied**
   - **Problem**: USB access requires host permissions
   - **Fix**: Try `--privileged` if `--device` fails
   - Or add udev rules on host server (advanced)

### Diagnostic Steps

**Check Deployment Logs:**
- Coolify → Your Application → Deployment Logs
- Look for:
  - ✅ "Starting pspkit-usbnetd daemon..."
  - ✅ "Listening for PSP connections on /dev/bus/usb"
  - ✅ "PSP connected! IP: 10.77.0.2"
  - ❌ "could not open /dev/bus/usb: Permission denied"
  - ❌ "another pspkit-usbnetd is already running"

**Verify USB on Host:**
```bash
ssh your-server-ip
ls /dev/bus/usb/
# Should output device numbers like: 001 002
```

**Check Container Status:**
- Coolify → Your Application → Overview
- Status should be "Running" (not "Restarting")
- Resource usage should be reasonable

### Common Error Messages

| Error | Meaning | Fix |
|-------|---------|-----|
| `could not open /dev/bus/usb` | USB passthrough not configured | Add `--device=/dev/bus/usb` or `--privileged` |
| `another pspkit-usbnetd is already running` | Another instance is running | Kill existing instance; only one at a time |
| `failed to bind USB device` | USB device not accessible | Check passthrough config; ensure PSP connected |
| `PSP not found` | PSP not connected or recognized | Connect PSP; verify firmware; check USB cable |
| `DNS resolution failed` | PSP can't resolve addresses | Add `--dns 8.8.8.8` or configure DNS |

---

## 📁 Repository Structure

```
pspbackonline-coolify/
├── Dockerfile              # Builds container with pspkit-usbnetd daemon
├── docker-compose.yml      # Docker Compose configuration
├── readme.md              # This file - basic overview
├── coolify-config.txt     # Coolify deployment configuration
├── pspkit-usbnetd-options.md  # All daemon options documented
├── troubleshooting-restarts.md  # Container restart troubleshooting
└── .git/                  # Git repository
```

### File Descriptions

| File | Purpose |
|------|---------|
| **Dockerfile** | Debian-based image; installs `curl`, downloads latest `pspkit-usbnetd` binary from GitHub releases; supports amd64 and arm64 architectures |
| **docker-compose.yml** | Coolify Docker Compose Empty configuration; includes USB device passthrough placeholders |
| **coolify-config.txt** | Coolify application configuration; port 2006 (required but not functionally used); USB passthrough instructions |
| **pspkit-usbnetd-options.md** | Complete documentation of all `pspkit-usbnetd --help` options; verbose, DNS, stats, ping modes |
| **troubleshooting-restarts.md** | Solutions for container restart loops; health check disabling; PSP connection requirements |
| **readme.md** | Basic project overview (original file) |

---

## 🤝 Contributing

### Bug Reports and Feature Requests
1. Check existing Issues first
2. Create new Issue with:
   - Clear title describing the problem/feature
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - Environment details (Coolify version, PSP firmware, etc.)

### Contributions
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Development
- Test on both amd64 and arm64 architectures
- Verify Docker build succeeds (`docker build .`)
- Test USB passthrough configuration
- Validate all daemon options work correctly
- Update documentation as needed

### Code of Conduct
- Be respectful in issues and pull requests
- Keep discussions focused on the project
- Help others successfully deploy and use the container

---

## 📄 License

This project is open source and available under the **MIT License**.

```
MIT License

Copyright (c) 2026 AhmadTchnology

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

**Third-Party Components:**

- **pspkit-usbnetd**: By chriopter (https://github.com/chriopter/pspkit-usbnet) - MIT License
- **Debian base image**: Official Debian project
- **Coolify**: By coollabsio (https://github.com/coollabsio/coolify) - Various licenses

---

## 📞 Need Help?

### Getting Support

1. **Check this README** - Most common questions are answered here
2. **Review Troubleshooting Section** - Container restarts, USB issues, PSP setup
3. **GitHub Issues** - Search existing discussions or create new issue
4. **Coolify Community** - Coolify Discord/forum for platform questions
5. **PSP Homebrew Communities** - PSP-Archive, ARK-4 Wiki, etc. for firmware questions

### When Creating an Issue, Include:

- ✅ Coolify version (from dashboard → Settings)
- ✅ PSP firmware version and type (PRO, ME, ARK-4, ARK-5, etc.)
- ✅ Coolify OS/Distribution (Debian, Ubuntu, etc.)
- ✅ USB cable type and quality
- ✅ Screenshots of Coolify deployment logs
- ✅ Output of `ls /dev/bus/usb/` on your server (if applicable)
- ✅ What you've already tried to fix the issue

### Useful Commands to Include

```bash
# Check Coolify app details
docker ps          # List running containers
docker logs <container-id>  # View container output
ls /dev/bus/usb/   # Check USB device availability
pspkit-usbnetd --help  # Show daemon options
```

---

## 🙏 Acknowledgments

- **chriopter**: Original pspkit-usbnetd developer (https://github.com/chriopter/pspkit-usbnet)
- **Coolify team**: coollabsio (https://github.com/coollabsio/coolify)
- **PSP homebrew community**: PSP-Archive, ARK team, various developers
- **All testers**: Those who try new and unusual container deployments

---

*Last updated: December 2026*
*Repository: https://github.com/AhmadTchnology/pspbackonline-coolify*