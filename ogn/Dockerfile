FROM debian:trixie-slim AS rtl-builder
ARG RTLSDR_BLOG_REV=67d4a4ed54e964be128a69c05bf95625a16c52d2
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates build-essential cmake pkg-config libusb-1.0-0-dev libfftw3-dev libpng-dev libconfig-dev libtool debhelper && rm -rf /var/lib/apt/lists/*
WORKDIR /build
RUN git clone https://github.com/rtlsdrblog/rtl-sdr-blog.git && cd rtl-sdr-blog && git checkout "$RTLSDR_BLOG_REV" && dpkg-buildpackage -b --no-sign
FROM debian:trixie-slim AS runtime
ARG TARGETARCH
ARG OGN_VERSION=0.3.3
ARG OGN_SOURCE_REV=5759a4c906cc640fca04607bf855113c5a115e6f
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates procserv tini python3 python3-libconf libusb-1.0-0 libfftw3-bin libpng16-16t64 libconfig11 wget tar && rm -rf /var/lib/apt/lists/*
COPY --from=rtl-builder /build/*.deb /tmp/debs/
RUN dpkg -i /tmp/debs/*.deb || (apt-get update && apt-get install -y -f) && rm -rf /tmp/debs /var/lib/apt/lists/*
WORKDIR /app/rtlsdr-ogn
# The upstream archive recreates /app/rtlsdr-ogn during extraction, so fetch
# the gravity model outside that directory and install it after unpacking.
RUN set -eux; arch="${TARGETARCH:-$(dpkg --print-architecture)}"; case "$arch" in arm64) bundle=arm64;; amd64) bundle=x64;; *) echo "Unsupported arch $arch" >&2; exit 1;; esac; wget -q -O /tmp/WW15MGH.DAC "https://raw.githubusercontent.com/VirusPilot/ogn-pi34/${OGN_SOURCE_REV}/WW15MGH.DAC"; wget -q -O /tmp/ogn.tgz "https://raw.githubusercontent.com/VirusPilot/ogn-pi34/${OGN_SOURCE_REV}/rtlsdr-ogn-bin-${bundle}-${OGN_VERSION}.tgz"; tar -xzf /tmp/ogn.tgz -C /app; mkdir -p /app/rtlsdr-ogn; cp /tmp/WW15MGH.DAC /app/rtlsdr-ogn/WW15MGH.DAC; rm /tmp/ogn.tgz /tmp/WW15MGH.DAC
COPY env2conf.py /app/env2conf.py
COPY startup.sh /app/startup.sh
COPY add-serial-868.sh /app/add-serial-868.sh
RUN chmod 0755 /app/startup.sh /app/env2conf.py /app/add-serial-868.sh
EXPOSE 8080 8082 8083 50000 50001
ENTRYPOINT ["/usr/bin/tini","--","/app/startup.sh"]
