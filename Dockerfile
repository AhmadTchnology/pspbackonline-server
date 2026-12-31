# PSP USB internet gateway (https://github.com/chriopter/pspkit-usbnet)
# The PSP must be plugged by USB into the machine that runs this container.
FROM debian:stable-slim AS builder
ARG TARGETARCH
ARG VERSION=v1.0.0
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*
RUN set -eu; \
    case "${TARGETARCH:-amd64}" in \
      amd64) arch=x86_64;  sum=9b9e42849857604ef7037540bba5aee356a919884a646f2a7c371c9240b69d30 ;; \
      arm64) arch=aarch64; sum=451e99b66495e940884e333847ac465c7361e0d09de7ddccc87cbfa0d85d1fde ;; \
      *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/chriopter/pspkit-usbnet/releases/download/${VERSION}/pspkit-usbnetd-linux-${arch}" -o /pspkit-usbnetd; \
    echo "${sum}  /pspkit-usbnetd" | sha256sum -c -; \
    chmod +x /pspkit-usbnetd

FROM debian:stable-slim
COPY --from=builder /pspkit-usbnetd /usr/local/bin/pspkit-usbnetd
# Runs as root: opening the USB device needs it, and there is no sudo here.
ENTRYPOINT ["/usr/local/bin/pspkit-usbnetd"]
# -v prints an event log. Never put --help here: it exits and the container loops.
CMD ["-v"]
