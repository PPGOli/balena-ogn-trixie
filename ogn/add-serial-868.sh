#!/bin/bash
set -e
echo "This writes serial 00000868 to the attached RTL-SDR. Type YES to continue:"
read -r a; [[ "$a" == YES ]] || exit 1
echo "Ensure only one dongle is connected; type ONE:"
read -r b; [[ "$b" == ONE ]] || exit 1
exec rtl_eeprom -s 00000868
