[CmdletBinding()]
param([switch]$RemoveEasyTier, [switch]$RemoveSecret)
$ErrorActionPreference = 'Continue'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$state = 'C:\ProgramData\EasyTier-P2P'
$routes = Join-Path $state 'routes.json'
if (Test-Path -LiteralPath $routes) {
    foreach ($r in (Get-Content -LiteralPath $routes -Raw | ConvertFrom-Json)) {
        Remove-NetRoute -DestinationPrefix $r.Prefix -InterfaceIndex $r.InterfaceIndex -NextHop $r.Gateway -PolicyStore ActiveStore -Confirm:$false -ErrorAction SilentlyContinue
    }
}
Unregister-ScheduledTask -TaskName 'EasyTier-P2P-Startup' -Confirm:$false -ErrorAction SilentlyContinue
$ssh = Join-Path $env:USERPROFILE '.ssh\config'
if (Test-Path -LiteralPath $ssh) {
    $text = Get-Content -LiteralPath $ssh -Raw
    $text = [regex]::Replace($text, '(?ms)^# BEGIN NAS-EASYTIER-P2P\r?\n.*?^# END NAS-EASYTIER-P2P\r?\n?', '')
    Set-Content -LiteralPath $ssh -Value $text -Encoding utf8
}
Stop-Process -Name easytier-core -Force -ErrorAction SilentlyContinue
if ($RemoveEasyTier) { Remove-Item -LiteralPath 'C:\Program Files\EasyTier' -Recurse -Force -ErrorAction SilentlyContinue }
if ($RemoveSecret) { Remove-Item -LiteralPath (Join-Path $env:USERPROFILE '.easytier_secret') -Force -ErrorAction SilentlyContinue }
Write-Host '[PASS] Project-owned configuration removed; Surfshark/Tailscale/WireGuard untouched'

