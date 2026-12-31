# pspbackonline-coolify
# PSPBackOnline / pspkit-usbnetd for Coolify
# ===========================================
#
# NOTE: This is a SPECIALIZED container for PSP USB networking.
# It is NOT a typical web application deployment.
#
# ⚠️ IMPORTANT: This requires physical PSP hardware connected via USB
#                to the host server running Coolify.
#
# PREREQUISITES:
# --------------
# 1. A PSP with custom firmware (PRO, ME, ARK-4, or ARK-5)
# 2. PSP USB cable connected to the host server
# 3. USB device passthrough enabled in Coolify/Docker
# 4. Host internet connection sharing configured
#
# QUICK START (after USB passthrough is configured):
# -------------------------------------------------
# 1. Deploy this app in Coolify
# 2. Ensure PSP is connected via USB
# 3. On PSP: Create connection "Hi-Speed USB" in Infrastructure Mode
# 4. Start the container - it will show "Connected" status
# 5. PSP should now have internet via USB
#
# COOLIFY DEPLOYMENT OPTIONS:
# ----------------------------
# Option A: Dockerfile build (recommended)
#   - Use the Dockerfile above
#   - Coolify will build and run the container
#
# Option B: Docker Compose Empty
#   - Use the docker-compose.yml below
#   - Add device passthrough configuration
#
# USB DEVICE PASSTHROUGH (required for this to work):
# ---------------------------------------------------
# Since this container needs USB access to communicate with the PSP,
# you must configure device passthrough when deploying in Coolify:
#
# For Coolify Docker App:
#   - Add: --device=/dev/bus/usb -v /dev/bus/usb:/dev/bus/usb
#   - Or for specific device: --device=/dev/bus/usb/001/002:/dev/bus/usb/001/002
#
# For Coolify Service (Docker Compose):
#   - Add to services section:
#     devices:
#       - /dev/bus/usb:/dev/bus/usb
#
# ALTERNATIVELY, use --privileged (less secure but simpler):
#   - deploy with: --privileged
#
# TROUBLESHOOTING:
# ----------------
# - If PSP doesn't connect: Check USB cable and PSP firmware
# - If permission errors: Ensure host has proper udev rules
# - If no internet: Check host's internet sharing setup
# - Logs: Check container runtime logs in Coolify
#
# DEVELOPER NOTES:
# ----------------
# This container wraps pspkit-usbnetd, the official gateway daemon
# by chriopter (https://github.com/chriopter/pspkit-usbnet).
#
# The daemon shares the host's internet connection with the PSP
# over the USB cable. The PSP sees itself as connected via Wi-Fi
# at IP 10.77.0.2 (or similar).
#
# One gateway serves up to four PSPs, each on its own cable.