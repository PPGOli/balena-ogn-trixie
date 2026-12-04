FROM --platform=linux/arm64 debian:trixie-slim
ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /app

RUN apt-get update && apt-get install --no-install-recommends -y \
    ca-certificates chrony gettext-base libpng16-16 libjpeg62-turbo \
    librtlsdr0 librtlsdr-dev rtl-sdr socat procserv wget unzip moreutils telnet \
    && rm -rf /var/lib/apt/lists/*

ARG OGN_VERSION=0.3.3
RUN set -eux; \
    test "$(dpkg --print-architecture)" = "arm64"; \
    wget -O /tmp/rtlsdr-ogn.tgz \
      "https://github.com/VirusPilot/ogn-pi34/raw/master/rtlsdr-ogn-bin-arm64-${OGN_VERSION}.tgz"; \
    tar -xzf /tmp/rtlsdr-ogn.tgz -C /app; \
    rm /tmp/rtlsdr-ogn.tgz

COPY ogn-template.conf /app/ogn-template.conf
COPY startup.sh /app/startup.sh
RUN chmod 0755 /app/startup.sh && cd /app/rtlsdr-ogn && \
    wget -O WW15MGH.DAC "https://github.com/VirusPilot/ogn-pi34/raw/master/WW15MGH.DAC" && \
    cp rtlsdr-ogn /etc/init.d/rtlsdr-ogn && \
    cp rtlsdr-ogn.conf /etc/rtlsdr-ogn.conf && \
    sed -i 's|/home/pi/rtlsdr-ogn|/app/rtlsdr-ogn|g' /etc/rtlsdr-ogn.conf && \
    sed -i 's| pi | root |g' /etc/rtlsdr-ogn.conf

EXPOSE 8080 8081 50000 50001
CMD ["/app/startup.sh"]
