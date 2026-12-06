#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  -f "${ROOT_DIR}/monitoring/prometheus/values.yaml"

echo "Monitoring stack installed in namespace 'monitoring'."
echo "Port-forward Grafana: kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3001:80"
