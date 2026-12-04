FROM debian:trixie-slim

ARG TARGETARCH
ARG OGN_VERSION=0.3.3
# Pin the upstream source revision so the receiver bundle and geoid grid are reproducible.
ARG OGN_SOURCE_REV=5759a4c906cc640fca04607bf855113c5a115e6f

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /app

RUN apt-get update && apt-get install --no-install-recommends -y \
    ca-certificates chrony gettext-base libpng16-16t64 libjpeg62-turbo \
    librtlsdr0 librtlsdr-dev rtl-sdr socat procserv wget unzip moreutils \
    telnet tar \
    && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    arch="${TARGETARCH:-$(dpkg --print-architecture)}"; \
    case "$arch" in \
      arm64) bundle="arm64" ;; \
      amd64) bundle="x64" ;; \
      *) echo "Unsupported build architecture: $arch" >&2; exit 1 ;; \
    esac; \
    wget -q -O /tmp/rtlsdr-ogn.tgz \
      "https://raw.githubusercontent.com/VirusPilot/ogn-pi34/${OGN_SOURCE_REV}/rtlsdr-ogn-bin-${bundle}-${OGN_VERSION}.tgz"; \
    tar -xzf /tmp/rtlsdr-ogn.tgz -C /app; \
    rm /tmp/rtlsdr-ogn.tgz

COPY ogn-template.conf /app/ogn-template.conf
COPY startup.sh /app/startup.sh

RUN chmod 0755 /app/startup.sh && cd /app/rtlsdr-ogn && \
    wget -q -O WW15MGH.DAC \
      "https://raw.githubusercontent.com/VirusPilot/ogn-pi34/${OGN_SOURCE_REV}/WW15MGH.DAC" && \
    cp rtlsdr-ogn /etc/init.d/rtlsdr-ogn && \
    cp rtlsdr-ogn.conf /etc/rtlsdr-ogn.conf && \
    sed -i 's|/home/pi/rtlsdr-ogn|/app/rtlsdr-ogn|g' /etc/rtlsdr-ogn.conf && \
    sed -i 's| pi | root |g' /etc/rtlsdr-ogn.conf

EXPOSE 8082 8083 50000 50001
CMD ["/app/startup.sh"]
