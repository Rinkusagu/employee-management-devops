#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  -f "${ROOT_DIR}/monitoring/prometheus/values.yaml" \
  -f "${ROOT_DIR}/monitoring/prometheus/values-kind.yaml" \
  --no-hooks \
  --timeout 10m

# Lightweight Grafana (chart Grafana is disabled in values-kind.yaml for low-RAM Kind).
kubectl apply -f "${ROOT_DIR}/monitoring/grafana-lite.yaml"

# Enable backend ServiceMonitor now that Prometheus Operator CRDs exist.
if helm status employee-backend -n application >/dev/null 2>&1; then
  helm upgrade --install employee-backend "${ROOT_DIR}/deploy/helm/employee-backend" -n application --set serviceMonitor.enabled=true
fi

echo "Monitoring stack installed in namespace 'monitoring'."
echo "Start UIs with: ./scripts/port-forward-all.ps1 (Windows) or kubectl port-forward commands in README."
echo "  Grafana:    http://localhost:3001  (admin/admin)"
echo "  Prometheus: http://localhost:9090"
echo "  Argo CD:    https://localhost:8080"
