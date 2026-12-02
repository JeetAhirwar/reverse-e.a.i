# REA (Reverse Engineer Anything) - Windows setup helper
#
# Usage:  powershell -ExecutionPolicy Bypass -File .\install.ps1
#
# Runs the official REA setup for your agent. Preview only:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 -DryRun
param(
    [string]$Client = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Get-NodeVersion {
    try { return (& node --version 2>$null) } catch { return $null }
}

$nodeVersion = Get-NodeVersion
if (-not $nodeVersion) {
    Write-Host "Node.js not found. Install Node.js 24 LTS or newer from https://nodejs.org/" -ForegroundColor Red
    exit 1
}

$parsed = $nodeVersion.TrimStart("v").Split(".")
$major = [int]$parsed[0]
$minor = [int]$parsed[1]
$patch = [int]$parsed[2]

$supported = ($major -eq 22 -and ($minor -gt 23 -or ($minor -eq 23 -and $patch -ge 4))) -or
             ($major -eq 24 -and ($minor -gt 22 -or ($minor -eq 22 -and $patch -ge 1))) -or
             ($major -eq 26 -and ($minor -gt 12 -or ($minor -eq 12 -and $patch -ge 1))) -or
             ($major -gt 26)

if (-not $supported) {
    Write-Host "Node.js $nodeVersion is not supported by REA." -ForegroundColor Red
    Write-Host "REA needs ^22.23.4 || ^24.22.1 || >=26.12.1. Upgrade Node.js and retry." -ForegroundColor Yellow
    Write-Host "Tip: nvm install 24.23.0; nvm use 24.23.0"
    exit 1
}

Write-Host "Node.js $nodeVersion OK" -ForegroundColor Green

$cliArgs = @("-y", "rea-agents@latest", "setup")
if ($Client) { $cliArgs += @("--client", $Client) }
if ($DryRun) { $cliArgs += @("--dry-run", "--json") }

Write-Host "Running: npx $($cliArgs -join ' ')" -ForegroundColor Cyan
& npx @cliArgs
exit $LASTEXITCODE
