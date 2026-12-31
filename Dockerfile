# Dockerfile for PSPBackOnline / pspkit-usbnetd on Coolify
# ---------------------------------------------------------
# This container runs the pspkit-usbnetd daemon which shares
# internet connectivity from your PC to a PSP over USB.
#
# PREREQUISITES for this to work:
# 1. A PSP with custom firmware (PRO, ME, ARK-4 or ARK-5)
# 2. PSP connected via USB cable to the host running this container
# 3. USB device passthrough from host to container
# 4. Host must have internet sharing capability
#
# WARNING: Running this on a Coolify server requires:
# - --privileged or --device flags for USB access
# - The PSP must be physically connected to the host server
# - This is NOT a typical "headless app deployment" use case
# ---------------------------------------------------------

# Use a minimal Debian base
FROM debian:stable-slim AS base

# Avoid interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# Install required dependencies
RUN apt-get update && apt-get install -y \
    ca-certificates \
    curl \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# Stage: Download pspkit-usbnetd daemon
# =============================================================================
FROM base AS builder

# Architecture detection - default to amd64, adjust for ARM if needed
ARG TARGETARCH

# Download the latest pspkit-usbnetd Linux binary
# This is the daemon that provides USB networking for PSP
# Source: https://github.com/chriopter/pspkit-usbnet
RUN case "$TARGETARCH" in \
      amd64) ARCH_URL="linux-x86_64" ;; \
      arm64) ARCH_URL="linux-aarch64" ;; \
      *) ARCH_URL="linux-x86_64" ;; \
    esac && \
    curl -fL "https://github.com/chriopter/pspkit-usbnet/releases/latest/download/pspkit-usbnetd-${ARCH_URL}" -o /usr/local/bin/pspkit-usbnetd && \
    chmod +x /usr/local/bin/pspkit-usbnetd

# =============================================================================
# Final stage
# =============================================================================
FROM base

# Copy the binary from builder
COPY --from=builder /usr/local/bin/pspkit-usbnetd /usr/local/bin/pspkit-usbnetd

# Create a non-root user for security
RUN useradd -m -s /bin/bash pspuser

# Set working directory
WORKDIR /home/pspuser

# Copy a config directory if needed (empty for now)
RUN mkdir -p /home/pspuser/.config

# Set user
USER pspuser

# Expose status/info port if needed (pspkit-usbnetd typically runs headless)
# The daemon outputs connection status to stdout/stderr

# Entrypoint runs the usbnetd daemon
# Additional flags may be needed depending on requirements
ENTRYPOINT ["/usr/local/bin/pspkit-usbnetd"]

# Default command with helpful options
# --help shows available options
CMD ["--help"]