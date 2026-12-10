$ErrorActionPreference = "Stop"

# Free ports we need
Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
  Where-Object { $_.LocalPort -in 8088, 8080, 3001, 9090 } |
  ForEach-Object {
    $proc = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
    if ($proc -and $proc.ProcessName -match "kubectl") {
      Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
    }
  }

Start-Sleep -Seconds 1

$pids = @()

function Start-Forward([string[]]$ArgsList) {
  $p = Start-Process -PassThru -WindowStyle Hidden kubectl -ArgumentList $ArgsList
  $script:pids += $p.Id
  return $p
}

Write-Host "Starting port-forwards..."

# App (ingress)
Start-Forward @("-n", "ingress-nginx", "port-forward", "svc/ingress-nginx-controller", "8088:80") | Out-Null

# Argo CD HTTPS (matches https://localhost:8080). Self-signed cert:
# in Edge/Chrome click Advanced → Continue to localhost (unsafe).
Start-Forward @("-n", "argocd", "port-forward", "svc/argocd-server", "8080:443") | Out-Null

# Grafana lite (Kind) or chart Grafana
if (kubectl get svc -n monitoring grafana-lite -o name 2>$null) {
  Start-Forward @("-n", "monitoring", "port-forward", "svc/grafana-lite", "3001:80") | Out-Null
} elseif (kubectl get svc -n monitoring kube-prometheus-stack-grafana -o name 2>$null) {
  Start-Forward @("-n", "monitoring", "port-forward", "svc/kube-prometheus-stack-grafana", "3001:80") | Out-Null
} else {
  Write-Host "Grafana service not found. Run .\scripts\setup-monitoring.ps1 first."
}

# Prometheus (if present)
if (kubectl get svc -n monitoring kube-prometheus-stack-prometheus -o name 2>$null) {
  Start-Forward @("-n", "monitoring", "port-forward", "svc/kube-prometheus-stack-prometheus", "9090:9090") | Out-Null
} else {
  Write-Host "Prometheus service not found. Run .\scripts\setup-monitoring.ps1 first."
}

Start-Sleep -Seconds 3

Write-Host ""
Write-Host "URLs (use localhost — ems.local needs .\scripts\add-hosts-ems.ps1 as Administrator):"
Write-Host "  App:        http://localhost:8088     (admin / admin123)"
Write-Host "  Argo CD:    https://localhost:8080    (admin / admin123)"
Write-Host "              If cert warning: Advanced → Continue to localhost"
Write-Host "  Grafana:    http://localhost:3001     (admin / admin) → Kind Cluster - All Pods"
Write-Host "  Prometheus: http://localhost:9090"
Write-Host ""
Write-Host "Port-forward PIDs: $($pids -join ', ')"
Write-Host "Stop with: Stop-Process -Id $($pids -join ',')"
