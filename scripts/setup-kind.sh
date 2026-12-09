#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLUSTER_NAME="ems-cluster"

echo "Creating Kind cluster (1 control-plane + 2 workers)..."
if kind get clusters 2>/dev/null | grep -qx "${CLUSTER_NAME}"; then
  echo "Cluster '${CLUSTER_NAME}' already exists. Deleting it first..."
  kind delete cluster --name "${CLUSTER_NAME}"
fi
kind create cluster --config "${ROOT_DIR}/kind/kind-config.yaml"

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
kubectl apply --server-side --force-conflicts -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --namespace argocd \
  --for=condition=available deployment/argocd-server \
  --timeout=300s

echo "Building application images..."
docker build -t employee-backend:latest "${ROOT_DIR}/backend"
docker build --build-arg NEXT_PUBLIC_API_URL= -t employee-frontend:latest "${ROOT_DIR}/frontend"
docker pull postgres:16-alpine

echo "Loading images into Kind..."
kind load docker-image employee-backend:latest --name "${CLUSTER_NAME}"
kind load docker-image employee-frontend:latest --name "${CLUSTER_NAME}"
if ! kind load docker-image postgres:16-alpine --name "${CLUSTER_NAME}"; then
  echo "kind load failed for postgres; importing via tar..."
  PG_TAR="${TMPDIR:-/tmp}/postgres-16-alpine.tar"
  docker save -o "${PG_TAR}" postgres:16-alpine
  for node in ems-cluster-control-plane ems-cluster-worker ems-cluster-worker2; do
    docker cp "${PG_TAR}" "${node}:/postgres.tar"
    docker exec "${node}" ctr -n k8s.io images import /postgres.tar >/dev/null
  done
fi

echo "Installing Helm charts into application namespace..."
helm upgrade --install postgresql "${ROOT_DIR}/deploy/helm/postgresql" -n application
# ServiceMonitor CRDs come with kube-prometheus-stack; enable later via setup-monitoring.
helm upgrade --install employee-backend "${ROOT_DIR}/deploy/helm/employee-backend" -n application --set serviceMonitor.enabled=false
helm upgrade --install employee-frontend "${ROOT_DIR}/deploy/helm/employee-frontend" -n application

echo
echo "Kind cluster ready (1 control-plane + 2 workers)."
echo "Expose URLs with: ./scripts/port-forward-app.ps1  (or kubectl port-forward below)"
echo "Then open http://localhost:8088  (login: admin / admin123)"
echo
echo "Optional next steps:"
echo "  1. kubectl -n ingress-nginx port-forward svc/ingress-nginx-controller 8088:80"
echo "  2. kubectl -n argocd port-forward svc/argocd-server 8080:443"
echo "  3. Monitoring: ./scripts/setup-monitoring.sh"
echo "  4. For GitOps sync, set repoURL in deploy/argocd/application.yaml then: kubectl apply -f deploy/argocd/application.yaml"
