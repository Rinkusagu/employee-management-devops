$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $PSScriptRoot

Write-Host "Creating Kind cluster (1 control-plane + 2 workers)..."
kind create cluster --config "$RootDir\kind\kind-config.yaml"

Write-Host "Installing ingress-nginx..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=180s

Write-Host "Creating namespaces..."
kubectl create namespace application --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

Write-Host "Installing Argo CD..."
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --namespace argocd --for=condition=available deployment/argocd-server --timeout=300s

Write-Host "Kind cluster ready."
Write-Host "Update deploy/argocd/application.yaml repoURL, then: kubectl apply -f deploy/argocd/application.yaml"
