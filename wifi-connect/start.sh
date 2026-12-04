#!/bin/bash
set -e
export DBUS_SYSTEM_BUS_ADDRESS="${DBUS_SYSTEM_BUS_ADDRESS:-unix:path=/host/run/dbus/system_bus_socket}"
if iwgetid -r >/dev/null 2>&1; then echo "WiFi already connected"; exec sleep infinity; fi
exec ./wifi-connect
