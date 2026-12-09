$ErrorActionPreference = "Stop"

# Stop stale kubectl port-forwards on these ports
Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
  Where-Object { $_.LocalPort -in 8088, 8080 } |
  ForEach-Object {
    $proc = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
    if ($proc -and $proc.ProcessName -match "kubectl") {
      Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
    }
  }

Start-Sleep -Seconds 1

Write-Host "Starting Kind URL forwards..."
$app = Start-Process -PassThru -WindowStyle Hidden kubectl -ArgumentList @(
  "-n", "ingress-nginx", "port-forward", "svc/ingress-nginx-controller", "8088:80"
)
$argo = Start-Process -PassThru -WindowStyle Hidden kubectl -ArgumentList @(
  "-n", "argocd", "port-forward", "svc/argocd-server", "8080:443"
)

Start-Sleep -Seconds 3

Write-Host ""
Write-Host "Working URLs (Kind hostPort is unreliable on Windows Docker/WSL):"
Write-Host "  App UI:      http://localhost:8088"
Write-Host "  App (named): http://ems.local:8088   (needs hosts entry)"
Write-Host "  Health:      http://localhost:8088/health"
Write-Host "  Metrics:     http://localhost:8088/metrics"
Write-Host "  Argo CD:     https://localhost:8080"
Write-Host "  Login:       admin / admin123"
Write-Host ""
Write-Host "Add hosts entry (Administrator): .\scripts\add-hosts-ems.ps1"
Write-Host "PIDs: app=$($app.Id) argo=$($argo.Id)"
Write-Host "Stop with: Stop-Process -Id $($app.Id),$($argo.Id)"
