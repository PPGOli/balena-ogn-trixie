#!/bin/bash
set -Eeuo pipefail
export APRS_Call="${STATION_NAME:-${APRS_Call:-}}"
export Position_Latitude="${STATION_LAT:-${Position_Latitude:-}}"
export Position_Longitude="${STATION_LON:-${Position_Longitude:-}}"
export Position_Altitude="${STATION_ALT_MSL_M:-${Position_Altitude:-}}"
export RF_FreqPlan="${FREQ_PLAN:-${RF_FreqPlan:-1}}"
export RF_DeviceSerial="${SDR_868_SERIAL:-${RF_DeviceSerial:-}}"
export RF_FreqCorr="${SDR_868_PPM:-${RF_FreqCorr:-0}}"
export RF_BiasTee="${SDR_868_BIAS_T_ENABLE:-${RF_BiasTee:-0}}"
export RF_GSM_CenterFreq="${GSM_CENTER_FREQ:-${RF_GSM_CenterFreq:-0}}"
export Demodulator_MergeServer="${MERGE_SERVER:-${Demodulator_MergeServer:-flarm-collector.opensky-network.org:20002}}"
export APRS_ToAserver="${TOA_SERVER:-${APRS_ToAserver:-ogn3.glidernet.org:50014}}"
python3 /app/env2conf.py > /app/rtlsdr-ogn/ogn.conf
cd /app/rtlsdr-ogn
/usr/bin/procServ -k '^X' --killsig 15 -x '^C' -i '^D' -f -c /app/rtlsdr-ogn 50000 ./ogn-rf ogn.conf &
rf=$!
/usr/bin/procServ -k '^X' --killsig 15 -x '^C' -i '^D' -f -c /app/rtlsdr-ogn 50001 ./ogn-decode ogn.conf &
decoder=$!
stop() { kill "$rf" "$decoder" 2>/dev/null || true; wait "$rf" "$decoder" 2>/dev/null || true; }
trap stop TERM INT
set +e; wait -n "$rf" "$decoder"; rc=$?; set -e
stop; exit "$rc"
