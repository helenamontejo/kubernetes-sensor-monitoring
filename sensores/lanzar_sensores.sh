#!/bin/bash
# Uso: ./lanzar_sensores.sh [normal|calor|frio]
# normal: sin alertas | calor: temperatura y humedad altas | frio: ambas bajas
cd "$(dirname "$0")"
case ${1:-normal} in
  normal) rango="-tmin 15 -tmax 25 -hmin 40 -hmax 60" ;;
  calor)  rango="-tmin 40 -tmax 45 -hmin 85 -hmax 95" ;;
  frio)   rango="-tmin -15 -tmax -5 -hmin 5 -hmax 15" ;;
  *) echo "Uso: $0 [normal|calor|frio]"; exit 1 ;;
esac
./parar_sensores.sh
: > sensores.log

sensor() { # ip puerto barrio latitud longitud nombre
  python3 fake_sensor.py -p 10 -gip "$1" -gp "$2" -j "$3" -la "$4" -lo "$5" -n "$6" $rango >> sensores.log 2>&1 &
  echo $! >> sensores.pid
}
V="192.168.49.2 30002 valderrivas"
B="192.168.58.2 30003 valdebernardo"
sensor $V 40.3946416 -3.6048526 Gran_Via_del_Este_Sur
sensor $V 40.4005532 -3.5986089 Gran_Via_del_Este_Norte
sensor $V 40.3955205 -3.6070537 Minerva
sensor $B 40.4003138 -3.6212336 Indalecio_Prieto
sensor $B 40.3963633 -3.6186566 Jose_Prat
sensor $B 40.4029232 -3.6232349 Ladera_de_los_Almendros
echo "6 sensores en marcha (${1:-normal}). Registro: sensores/sensores.log"
