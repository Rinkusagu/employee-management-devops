$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $PSScriptRoot
$ClusterName = "ems-cluster"

Write-Host "Creating Kind cluster (1 control-plane + 2 workers)..."
$existing = @()
try {
  $existing = @(cmd /c "kind get clusters 2>nul")
} catch {
  $existing = @()
}
if ($existing -contains $ClusterName) {
  Write-Host "Cluster '$ClusterName' already exists. Deleting it first..."
  kind delete cluster --name $ClusterName
}
kind create cluster --config "$RootDir\kind\kind-config.yaml"

Write-Host "Installing ingress-nginx..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=180s

Write-Host "Creating namespaces..."
kubectl create namespace application --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

Write-Host "Installing Argo CD..."
kubectl apply --server-side --force-conflicts -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --namespace argocd --for=condition=available deployment/argocd-server --timeout=300s

Write-Host "Building application images..."
docker build -t employee-backend:latest "$RootDir\backend"
docker build --build-arg NEXT_PUBLIC_API_URL= -t employee-frontend:latest "$RootDir\frontend"
docker pull postgres:16-alpine

Write-Host "Loading images into Kind..."
kind load docker-image employee-backend:latest --name $ClusterName
kind load docker-image employee-frontend:latest --name $ClusterName
try {
  kind load docker-image postgres:16-alpine --name $ClusterName
} catch {
  Write-Host "kind load failed for postgres; importing via tar..."
  $pgTar = Join-Path $env:TEMP "postgres-16-alpine.tar"
  docker save -o $pgTar postgres:16-alpine
  foreach ($node in @("ems-cluster-control-plane", "ems-cluster-worker", "ems-cluster-worker2")) {
    docker cp $pgTar "${node}:/postgres.tar"
    docker exec $node ctr -n k8s.io images import /postgres.tar | Out-Null
  }
}

Write-Host "Installing Helm charts into application namespace..."
helm upgrade --install postgresql "$RootDir\deploy\helm\postgresql" -n application
# ServiceMonitor CRDs come with kube-prometheus-stack; enable later via setup-monitoring.
helm upgrade --install employee-backend "$RootDir\deploy\helm\employee-backend" -n application --set serviceMonitor.enabled=false
helm upgrade --install employee-frontend "$RootDir\deploy\helm\employee-frontend" -n application

Write-Host ""
Write-Host "Kind cluster ready (1 control-plane + 2 workers)."
Write-Host "Expose UIs with: .\scripts\port-forward-all.ps1"
Write-Host "App: http://localhost:8088  (admin / admin123)"
Write-Host ""
Write-Host "Optional next steps:"
Write-Host "  1. Hosts name: .\scripts\add-hosts-ems.ps1  (Administrator) for http://ems.local:8088"
Write-Host "  2. Monitoring: .\scripts\setup-monitoring.ps1"
Write-Host "  3. GitOps: set repoURL in deploy/argocd/application.yaml then kubectl apply -f deploy/argocd/application.yaml"
