#!/bin/bash
# Para solo los sensores lanzados con lanzar_sensores.sh
cd "$(dirname "$0")"
[ -f sensores.pid ] || exit 0
while read -r pid; do
  grep -qa fake_sensor.py "/proc/$pid/cmdline" 2>/dev/null && kill "$pid"
done < sensores.pid
rm -f sensores.pid
