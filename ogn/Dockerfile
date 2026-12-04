FROM debian:trixie-slim AS rtl-builder
ARG RTLSDR_BLOG_REV=67d4a4ed54e964be128a69c05bf95625a16c52d
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates build-essential cmake pkg-config libusb-1.0-0-dev libfftw3-dev libpng-dev libconfig-dev libtool debhelper && rm -rf /var/lib/apt/lists/*
WORKDIR /build
RUN git clone https://github.com/rtlsdrblog/rtl-sdr-blog.git && cd rtl-sdr-blog && git checkout "$RTLSDR_BLOG_REV" && dpkg-buildpackage -b --no-sign
FROM debian:trixie-slim AS runtime
ARG TARGETARCH
ARG OGN_UPSTREAM_REV=5759a4c906cc640fca04607bf855113c5a115e6f
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates procserv tini python3 python3-libconf libusb-1.0-0 libfftw3-bin libpng16-16t64 libconfig11 wget tar && rm -rf /var/lib/apt/lists/*
COPY --from=rtl-builder /build/*.deb /tmp/debs/
RUN dpkg -i /tmp/debs/*.deb || (apt-get update && apt-get install -y -f) && rm -rf /tmp/debs /var/lib/apt/lists/*
WORKDIR /app
LABEL org.opencontainers.image.version="0.3.3" org.opencontainers.image.title="OGN receiver" org.opencontainers.image.vendor="VirusPilot"
ENV OGN_VERSION="0.3.3" OGN_VENDOR="VirusPilot"
# Fetch the versioned ARM64/x64 OGN bundle and geoid grid from the same
# immutable VirusPilot/ogn-pi34 commit (rather than Glidernet's moving latest feed).
RUN set -eux; case "${TARGETARCH:-$(dpkg --print-architecture)}" in arm64) bundle=rtlsdr-ogn-bin-arm64-0.3.3.tgz;; amd64) bundle=rtlsdr-ogn-bin-x64-0.3.3.tgz;; *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1;; esac; base="https://raw.githubusercontent.com/VirusPilot/ogn-pi34/$OGN_UPSTREAM_REV"; wget -q -O /tmp/ogn.tgz "$base/$bundle"; wget -q -O /app/WW15MGH.DAC "$base/WW15MGH.DAC"; tar -xzf /tmp/ogn.tgz -C /app; dir="$(find /app -maxdepth 1 -type d -name 'rtlsdr-ogn*' -print -quit)"; test -n "$dir"; ln -s "$dir" /app/rtlsdr-ogn; cp /app/WW15MGH.DAC "$dir/WW15MGH.DAC"; rm /tmp/ogn.tgz /app/WW15MGH.DAC
COPY env2conf.py /app/env2conf.py
COPY startup.sh /app/startup.sh
COPY add-serial-868.sh /app/add-serial-868.sh
RUN chmod 0755 /app/startup.sh /app/env2conf.py /app/add-serial-868.sh
EXPOSE 8080 8082 8083 50000 50001
ENTRYPOINT ["/usr/bin/tini","--","/app/startup.sh"]
