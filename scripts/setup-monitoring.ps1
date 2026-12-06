$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $PSScriptRoot

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack `
  --namespace monitoring `
  --create-namespace `
  -f "$RootDir\monitoring\prometheus\values.yaml"

Write-Host "Monitoring stack installed."
Write-Host "Port-forward Grafana: kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3001:80"
