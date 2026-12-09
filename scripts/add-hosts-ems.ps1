# Run in Administrator PowerShell:
#   .\scripts\add-hosts-ems.ps1

$ErrorActionPreference = "Stop"
$hostsPath = "$env:SystemRoot\System32\drivers\etc\hosts"
$line = "127.0.0.1 ems.local"
$content = Get-Content $hostsPath -ErrorAction Stop

if ($content -match "^\s*127\.0\.0\.1\s+ems\.local\s*$") {
  Write-Host "hosts already contains ems.local"
  exit 0
}

Add-Content -Path $hostsPath -Value "`r`n$line"
Write-Host "Added: $line"
Write-Host "Open http://ems.local:8088"
