FROM debian:trixie-slim
ARG TARGETARCH
ARG WIFI_CONNECT_VERSION=4.4.0
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl dnsmasq wireless-tools && rm -rf /var/lib/apt/lists/*
WORKDIR /usr/src/app
RUN set -eux; case "${TARGETARCH:-amd64}" in arm64) arch=aarch64;; amd64) arch=x86_64;; arm) arch=armv7hf;; *) exit 1;; esac; curl -fL "https://github.com/balena-io/wifi-connect/releases/download/v${WIFI_CONNECT_VERSION}/wifi-connect-v${WIFI_CONNECT_VERSION}-linux-${arch}.tar.gz" | tar -xz
COPY start.sh .
RUN chmod 0755 start.sh
CMD ["bash","start.sh"]
