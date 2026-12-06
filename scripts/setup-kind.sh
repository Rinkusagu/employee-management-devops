#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Creating Kind cluster (1 control-plane + 2 workers)..."
kind create cluster --config "${ROOT_DIR}/kind/kind-config.yaml" || true

echo "Installing ingress-nginx..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s

echo "Creating namespaces..."
kubectl create namespace application --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

echo "Installing Argo CD..."
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --namespace argocd \
  --for=condition=available deployment/argocd-server \
  --timeout=300s

echo "Kind cluster ready. Next:"
echo "  1. Load images: kind load docker-image <image> --name ems-cluster"
echo "  2. Update deploy/argocd/application.yaml repoURL"
echo "  3. kubectl apply -f deploy/argocd/application.yaml"
echo "  4. ./scripts/setup-monitoring.sh"
