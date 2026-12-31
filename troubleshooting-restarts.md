# Troubleshooting: Container Keeps Restarting
# ============================================
# Common causes and fixes for pspkit-usbnetd container restarts
# ------------------------------------------------------------

# Issue: Container enters restart loop or fails health checks
# Symptoms: Coolify shows container status as "Restarting" or
#           "Unhealthy", container restarts every few seconds

# =============================================================================
# Cause 1: Health Check Configuration
# =============================================================================

# Problem: Coolify's default health check may be checking ports
#          that don't exist (pspkit-usbnetd is headless)

# Solution: Disable or customize the health check

# In Coolify, go to application settings:
# 1. Navigate to your PSPBackOnline application
# 2. Click "General" in the left sidebar
# 3. Find "Health Check" section
# 4. Option A: Disable health check entirely
#    - Set "Health Check Type" to "NONE" or "Disabled"
#    - Or set interval to very long (e.g., 999999s)
# 
# Option B: Custom health check
#    - Use a command that checks for USB presence
#    - Or simply disable it since this isn't a web app

# =============================================================================
# Cause 2: No PSP Connected (Expected Behavior)
# =============================================================================

# Problem: pspkit-usbnetd "waits for the PSP and finds it again 
#          after every power cycle" - but if no PSP is connected,
#          the daemon may exit or health check may fail

# Solution: This is EXPECTED if no PSP is connected

# The daemon behavior:
# - Runs in foreground until killed
# - Waits for PSP to be connected
# - If no PSP: may keep running or exhibit exit behavior
# - Designed for when PSP IS physically connected

# FIX: Connect the PSP via USB to the Coolify server host
#      Then the container should stabilize

# =============================================================================
# Cause 3: USB Device Passthrough Not Working
# =============================================================================

# Problem: --device or --privileged not properly configured
#          Daemon can't access USB bus, fails to start

# Solution: Verify USB passthrough configuration

# Checklist in Coolify:
# 1. Application → General → Custom Docker Options
# 2. Ensure one of these is set:
#    --device=/dev/bus/usb -v /dev/bus/usb:/dev/bus/usb
#    OR --privileged
# 3. Save application
# 4. Redeploy

# Alternative: Test USB access on host server
#   ssh your-server-ip
#   ls /dev/bus/usb/
#   Should show: 001 002 (or similar)
#   If empty, USB passthrough not working

# =============================================================================
# Cause 4: Container Resource Issues
# =============================================================================

# Problem: Coolify resource limits causing OOM restart

# Solution: Check resource allocation
# 1. In Coolify → Application → General
# 2. Verify Memory limit is reasonable (at least 512MB)
# 3. Verify CPU allocation is at least 1 core
# 4. Try increasing resources if constrained

# =============================================================================
# Cause 5: Docker Build/Deployment Issue
# =============================================================================

# Problem: Earlier curl fix may not have fully deployed

# Solution: Force a fresh redeploy
# 1. Coolify → Application → Redeploy
# 2. Or: Git push to trigger new build
# 3. Check deployment logs for errors

# =============================================================================
# Recommended Troubleshooting Steps
# =============================================================================

# STEP 1: Check Deployment Logs
# ------------------------------
# In Coolify, go to your application → Deployment Logs
# Look for:
# - "pspkit-usbnetd" startup messages
# - Error messages about USB
# - Health check results
# - Exit codes

# STEP 2: Verify USB Passthrough
# ----------------------------
# 1. Go to Application → General → Custom Docker Options
# 2. Confirm --device or --privileged is set
# 3. Redeploy after changing
# 4. Check if "Connected" appears in logs

# STEP 3: Connect the PSP
# -----------------------
# 1. Physically connect PSP via USB to Coolify server
# 2. On PSP: Network Settings → Infrastructure Mode
# 3. Create "Hi-Speed USB" connection
# 4. Wait a few seconds for daemon to detect

# STEP 4: Disable Health Check (If needed)
# ----------------------------------------
# 1. Application → General → Health Check
# 2. Set to "NONE" or disable
# 3. Redeploy
# 4. Container should stop restarting

# STEP 5: Check Container Status
# ------------------------------
# 1. Coolify → Application → Overview
# 2. Look at container status
# 3. Is it "Running" or "Restarting"?
# 4. Check resource usage

# =============================================================================
# Quick Fix Commands
# =============================================================================

# If you have SSH access to the Coolify server:

# View running containers
docker ps

# Check specific container logs
docker logs <container-name-or-id>

# Restart the container manually
docker restart <container-name-or-id>

# Enter container to debug
docker exec -it <container-id> bash

# Inside container: check if pspkit-usbnetd is running
ps aux | grep pspkit
# Or: ./pspkit-usbnetd (runs in foreground)

# =============================================================================
# Recommended Configuration Changes
# =============================================================================

# In your Dockerfile, consider adding a health check script:
# But for pspkit-usbnetd, it's better to just disable Coolify's health check
# since it's not a web service and has no HTTP endpoint.

# Better approach: Use docker-compose or Coolify settings to disable health:

# In coolify-config.txt or Coolify UI:
# - Health check: DISABLED
# - Interval: 999999s (effectively disabled)
# - Retries: 0

# =============================================================================
# Final Recommendation
# =============================================================================

# 1. **Disable Coolify health check** - This is the #1 fix
#    - Health checks are for web apps; pspkit-usbnetd has no HTTP
#    - Disabling prevents restart loop from false health failures

# 2. **Connect PSP via USB** - Essential for daemon to work
#    - Physical PSP + USB cable to server
#    - "Hi-Speed USB" connection on PSP

# 3. **Verify USB passthrough** - Ensure --device or --privileged
#    - Without this, container can't access USB bus

# 4. **Redeploy** - After making changes
#    - Coolify needs to rebuild/start container with new config

# The container restarting is MOST LIKELY caused by:
# - Health check failing (daemon has no HTTP endpoint)
# - OR no PSP connected (daemon waiting behavior)
# - OR USB passthrough misconfigured

# Start with Step 1 (disable health check) and Step 2 (connect PSP)
