$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $PSScriptRoot

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack `
  --namespace monitoring `
  --create-namespace `
  -f "$RootDir\monitoring\prometheus\values.yaml" `
  -f "$RootDir\monitoring\prometheus\values-kind.yaml" `
  --no-hooks `
  --timeout 10m

# Lightweight Grafana + Kind pods dashboard
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create configmap grafana-dashboards -n monitoring `
  --from-file=kind-pods.json="$RootDir\monitoring\grafana\dashboard-kind-pods.json" `
  --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "$RootDir\monitoring\grafana-lite.yaml"

# Enable backend ServiceMonitor now that Prometheus Operator CRDs exist.
if (helm status employee-backend -n application 2>$null) {
  helm upgrade --install employee-backend "$RootDir\deploy\helm\employee-backend" -n application --set serviceMonitor.enabled=true
}

Write-Host "Monitoring stack installed."
Write-Host "Start UIs: .\scripts\port-forward-all.ps1"
Write-Host "  Grafana:    http://localhost:3001  (admin/admin) → Kind Cluster — All Pods"
Write-Host "  Prometheus: http://localhost:9090"
Write-Host "  Argo CD:    https://localhost:8080  (admin/admin123; Advanced → Continue)"
