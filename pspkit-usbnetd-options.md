# pspkit-usbnetd Daemon Options
# ==============================
# Output from: pspkit-usbnetd --help
# Source: https://github.com/chriopter/pspkit-usbnet
# --------------------------------------------------------

# The gateway daemon that provides USB networking for PSP
# Shares host internet with PSP over USB cable

# =============================================================================
# Available Options
# =============================================================================

# -v, --verbose
#   Show the event log instead of the connection steps
#   Twice (-v -v or --verbose --verbose): shows every frame too
#   Useful for debugging connection issues

# --dns IP
#   Set the nameserver for PSP DNS queries
#   Instead of using /etc/resolv.conf (host's DNS)
#   Default: 1.1.1.1 (Cloudflare DNS)
#   May be given more than once for multiple DNS servers
#   Example: --dns 8.8.8.8 --dns 1.1.1.1
#   Important: DNS is how the PSP resolves web addresses
#   Useful when host doesn't have ideal DNS setup

# --stats
#   Print data totals every 10 seconds
#   Only when statistics change
#   Useful for monitoring data usage
#   Shows in the event log when verbose mode is on

# --ping
#   Test mode: ARP for 10.77.0.2, then 5 ICMP echo requests
#   From 10.77.0.1 (the host)
#   Print round-trip times
#   Exit after the test completes
#   Useful for verifying connectivity
#   - Exit status 0: every echo was answered
#   - Exit status 1: no ARP answer, or echo went unanswered
#   - Helps troubleshoot "PSP not connecting" issues

# -h, --help
#   Show this help text
#   Same output as displayed above

# -V, --version
#   Show the version of pspkit-usbnetd
#   Confirms which version is running

# =============================================================================
# Exit Status Codes
# =============================================================================

# 0   --ping: every echo was answered (also --help, --version)
# 1   Another pspkit-usbnetd is already running;
#     the gateway stopped on an internal error;
#     --ping: no ARP answer, or an echo went unanswered
# 2   Wrong command line
# 3   --ping: no PSP on USB, no usbnet interface,
#     or it cannot be claimed

# =============================================================================
# Important Notes
# =============================================================================

# "The gateway itself never exits on its own;
# it ends by signal (SIGINT, SIGTERM),
# with the shell's usual 130 or 143."

# "Up to 4 PSPs are served at once, each on its own cable.
# Each cable is a LAN of its own with these same addresses:
# PSP gets 10.77.0.2/24, router and DNS 10.77.0.1"
# PSPs do not see each other on different cables.

# "10.77.0.1 itself stands for this computer:
# the PSP reaches local services there (as 127.0.0.1)."

# USB access may require permission or a driver;
# the gateway guides you through setup.

# The interface is USB 054c:01c9 (the interface of class 0xfd).

# =============================================================================
# Practical Usage Examples
# =============================================================================

# Basic run (default - waits for PSP):
#   pspkit-usbnetd

# With verbose logging:
#   pspkit-usbnetd -v

# Very verbose (every frame):
#   pspkit-usbnetd -v -v

# Custom DNS:
#   pspkit-usbnetd --dns 8.8.8.8

# Multiple DNS servers:
#   pspkit-usbnetd --dns 8.8.8.8 --dns 1.1.1.1

# Statistics mode:
#   pspkit-usbnetd --stats

# Connectivity test:
#   pspkit-usbnetd --ping

# Full verbose with stats:
#   pspkit-usbnetd -v --stats

# Combined verbose, custom DNS, and stats:
#   pspkit-usbnetd -v --dns 8.8.8.8 --stats

# =============================================================================
# Coolify Integration Notes
# =============================================================================

# In the Coolify Docker container, pspkit-usbnetd runs as the entrypoint.
# The Coolify Dockerfile sets CMD to ["--help"] by default, but the
# ENTRYPOINT runs /usr/local/bin/pspkit-usbnetd without arguments.

# Default behavior (no args): daemon runs in foreground, waits for PSP
# This is the intended mode for Coolify deployment

# If needing to pass options, modify the Dockerfile CMD or
# add them to Coolify's Custom Docker Options (though Coolify
# manages the entrypoint, so options would need to be in the
# Dockerfile itself)

# Example Dockerfile modification:
#   CMD ["--dns", "8.8.8.8"]
#   Or: CMD ["--ping"] (for testing)

# =============================================================================
# Troubleshooting with These Options
# =============================================================================

# If PSP can't connect to internet:
#   1. Try: pspkit-usbnetd --ping
#   2. Check: pspkit-usbnetd -v (see event log)
#   3. Verify DNS: pspkit-usbnetd --dns 8.8.8.8

# If multiple PSPs:
#   Each gets its own 10.77.0.x address
#   Logs name them by model: "PSP Go", "PSP 1", "PSP 2"

# If "another pspkit-usbnetd is already running":
#   Only one instance can run at a time
#   Kill existing instance before starting new

# =============================================================================
# Repository
# =============================================================================
# Source: https://github.com/chriopter/pspkit-usbnet
# Dockerfile downloads latest release automatically
