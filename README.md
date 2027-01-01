# Environmental sensor monitoring on Kubernetes

Cloud computing coursework, completed in December 2026. Simulated temperature and humidity sensors in two neighbourhoods of Madrid (Valderrivas and Valdebernardo) are monitored with one Kubernetes cluster each. Prometheus collects the measurements and computes the neighbourhood averages, Alertmanager sends a notification when an average goes out of range and Grafana shows both neighbourhoods together.

![Grafana dashboard with the sensors of Valderrivas on a map and their temperature and humidity](images/grafana.png)

*Dashboard for Valderrivas. Map data © OpenStreetMap contributors.*

## Architecture

```mermaid
flowchart LR
    S1[3 sensors] --> P1
    S2[3 sensors] --> P2
    subgraph C1[Cluster 1: Valderrivas]
        P1[Pushgateway x2] --> R1[Prometheus] --> A1[Alertmanager]
    end
    subgraph C2[Cluster 2: Valdebernardo]
        P2[Pushgateway x3] --> R2[Prometheus] --> A2[Alertmanager]
    end
    A1 --> W[Webhook]
    A2 --> T[Telegram]
    R1 --> G[Grafana]
    R2 --> G
```

An alert fires when an average stays out of range for 20 seconds: temperature above 35 °C or below 0 °C, or humidity above 80 % or below 20 %.

## Contents

| Path | Content |
|---|---|
| `valderrivas/`, `valdebernardo/` | Kubernetes manifests, Prometheus rules and Alertmanager configuration of each cluster |
| `desplegar.sh` | Deploys a phase (1 to 4) in both clusters |
| `grafana/` | Grafana with its data sources and dashboard, run with Docker Compose |
| `sensores/` | Scripts that start and stop the six sensors |
| `acceso-windows/` | nginx proxy to open the web pages from Windows when the clusters run in WSL |

The phases are: 1, Pushgateway; 2, Prometheus; 3, Ingress; 4, alerts. Comments and resource names are in Spanish.

## How to run
Docker, minikube, kubectl and Python 3 are needed.

The sensor program, `fake_sensor.py`, was provided by the course and is not included. The scripts expect it in `sensores/`: it pushes the `temperatura` and `humedad` metrics to a Pushgateway. Each sensor is identified by its name (`instance`) and sends its coordinates (`lat`, `lon`) and unit (`unidades`) as labels, with the neighbourhood as the job name.

1. Start the two clusters with the Ingress addon:

       minikube start -p minikube1
       minikube start -p minikube2
       minikube addons enable ingress -p minikube1
       minikube addons enable ingress -p minikube2

2. Check with `minikube ip -p minikube1` and `minikube ip -p minikube2` that the addresses are `192.168.49.2` and `192.168.58.2` (change them in the files if not) and add these names to `/etc/hosts`:

       192.168.49.2 valderrivas.monitor.es alertas.valderrivas.monitor.es
       192.168.58.2 valdebernardo.monitor.es

3. Create the secrets for the notifications with your own values. They are never stored in the repository:

       kubectl --context=minikube1 create secret generic alertmanager-valderrivas --from-literal=webhook_url='YOUR_WEBHOOK_URL'
       kubectl --context=minikube2 create secret generic alertmanager-valdebernardo --from-literal=bot_token='YOUR_BOT_TOKEN' --from-literal=chat_id='YOUR_CHAT_ID'

4. Deploy the four phases, start the sensors and start Grafana:

       for phase in 1 2 3 4; do ./desplegar.sh $phase; done
       ./sensores/lanzar_sensores.sh normal
       (cd grafana && docker compose up -d)

Grafana is at http://localhost:3000. To trigger the alerts, start the sensors with `calor` or `frio` instead of `normal`.
