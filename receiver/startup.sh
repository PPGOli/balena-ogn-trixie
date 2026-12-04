#!/bin/bash
set -eu

: "${STATION_LAT:?Set STATION_LAT}"
: "${STATION_LON:?Set STATION_LON}"
: "${STATION_ALT_MSL_M:?Set STATION_ALT_MSL_M}"
: "${STATION_NAME:?Set STATION_NAME}"
: "${SDR_868_SERIAL:=868}"
: "${SDR_868_PPM:=0}"
: "${SDR_868_BIAS_T_ENABLE:=0}"
: "${FREQ_PLAN:=0}"
: "${GSM_CENTER_FREQ:=0}"
: "${TOA_SERVER:=ogn3.glidernet.org:50014}"
: "${MERGE_SERVER:=flarm-collector.opensky-network.org:20002}"
export SDR_868_SERIAL SDR_868_PPM SDR_868_BIAS_T_ENABLE FREQ_PLAN GSM_CENTER_FREQ TOA_SERVER MERGE_SERVER

envsubst < /app/ogn-template.conf > /app/rtlsdr-ogn/Template.conf
/etc/init.d/rtlsdr-ogn start

cd /app/rtlsdr-ogn

# Debian's procServ wrapper binds its TCP interfaces to loopback; proxy them
# into the container network namespace for Docker/Balena port publishing.
socat TCP-LISTEN:50000,fork,bind=0.0.0.0 TCP4:localhost:50000 &
proxy_50000=$!
socat TCP-LISTEN:50001,fork,bind=0.0.0.0 TCP4:localhost:50001 &
proxy_50001=$!

cleanup() {
  kill "$proxy_50000" "$proxy_50001" 2>/dev/null || true
  wait "$proxy_50000" "$proxy_50001" 2>/dev/null || true
}
trap cleanup TERM INT

# Keep the container alive while both proxies are healthy. If either dies,
# terminate its sibling and let the container restart policy recover it.
if wait -n "$proxy_50000" "$proxy_50001"; then
  exit_code=0
else
  exit_code=$?
fi
cleanup
exit "$exit_code"
