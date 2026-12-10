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

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create configmap grafana-dashboards -n monitoring \
  --from-file=kind-pods.json="${ROOT_DIR}/monitoring/grafana/dashboard-kind-pods.json" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "${ROOT_DIR}/monitoring/grafana-lite.yaml"

if helm status employee-backend -n application >/dev/null 2>&1; then
  helm upgrade --install employee-backend "${ROOT_DIR}/deploy/helm/employee-backend" -n application --set serviceMonitor.enabled=true
fi

echo "Monitoring stack installed."
echo "  Grafana:    http://localhost:3001  (admin/admin) → Kind Cluster — All Pods"
echo "  Prometheus: http://localhost:9090"
echo "  Argo CD:    https://localhost:8080  (admin/admin123; Advanced → Continue)"
