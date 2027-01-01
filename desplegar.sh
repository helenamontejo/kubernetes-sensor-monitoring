#!/bin/bash
# Uso: ./desplegar.sh <1|2|3|4>   Despliega esa fase en los dos barrios.
set -euo pipefail
cd "$(dirname "$0")"
fase=${1:?Uso: ./desplegar.sh <1|2|3|4>}

configmap() { # contexto nombre ficheros...
  local ctx=$1 nombre=$2; shift 2
  kubectl --context="$ctx" create configmap "$nombre" "${@/#/--from-file=}" \
    --dry-run=client -o yaml | kubectl --context="$ctx" apply -f -
}

for par in minikube1:valderrivas minikube2:valdebernardo; do
  ctx=${par%%:*}; b=${par##*:}; k="kubectl --context=$ctx"
  echo "== Fase $fase: $b ($ctx)"
  case $fase in
    1) $k apply -f "$b/fase1-pushgateway.yaml"
       $k rollout status "deployment/pushgateway-$b" --timeout=180s ;;
    2) configmap "$ctx" "prometheus-$b" "$b"/fase2-config/prom.{yml,rules}
       $k apply -f "$b/fase2-prometheus.yaml"
       $k rollout restart "deployment/prometheus-$b"
       $k rollout status "deployment/prometheus-$b" --timeout=240s ;;
    3) $k apply -f "$b/fase3-ingress.yaml" ;;
    4) configmap "$ctx" "alertmanager-$b" "$b/fase4-config/alertmanager.yml"
       $k apply -f "$b/fase4-alertmanager.yaml" -f "$b/fase4-ingress.yaml"
       configmap "$ctx" "prometheus-$b" "$b"/fase4-config/prom.{yml,rules}
       $k rollout restart "deployment/alertmanager-$b" "deployment/prometheus-$b"
       $k rollout status "deployment/alertmanager-$b" --timeout=240s
       $k rollout status "deployment/prometheus-$b" --timeout=240s ;;
    *) echo "Fase no válida: $fase"; exit 1 ;;
  esac
done
