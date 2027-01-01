#!/bin/bash
# Para solo los sensores lanzados con start_sensors.sh
cd "$(dirname "$0")"
[ -f sensors.pid ] || exit 0
while read -r pid; do
  grep -qa fake_sensor.py "/proc/$pid/cmdline" 2>/dev/null && kill "$pid"
done < sensors.pid
rm -f sensors.pid
