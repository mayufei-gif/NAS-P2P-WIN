[CmdletBinding()]
param([Parameter(Mandatory)][string]$StateRoot)
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$exe = 'C:\Program Files\EasyTier\easytier-core.exe'
$secretPath = Join-Path $env:USERPROFILE '.easytier_secret'
if (-not (Test-Path -LiteralPath $exe)) { throw 'EasyTier is not installed.' }
if (-not (Test-Path -LiteralPath $secretPath)) { throw 'EasyTier secret file is missing.' }
if (Get-CimInstance Win32_Process -Filter "Name = 'easytier-core.exe'" -ErrorAction SilentlyContinue) {
    Write-Host '[PASS] EasyTier process already running'
    return
}
$log = Join-Path $StateRoot 'logs'
New-Item -ItemType Directory -Force -Path $log | Out-Null
$args = @(
    '-d',
    '--network-name', 'ET-P2P-20260816',
    '--private-mode',
    '--latency-first',
    '--peers', 'tcp://39.108.52.138:11010',
    '--stun-servers', 'stun.easytier.cn',
    '--listeners', 'tcp://0.0.0.0:11010',
    '--listeners', 'udp://0.0.0.0:11010',
    '--rpc-portal', '127.0.0.1:15888',
    '--manual-routes', '10.201.0.0/24',
    '--file-log-dir', $log,
    '--bind-device', ((& (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'Find-PhysicalNetwork.ps1') | Select-Object -First 1).Name)
)
$previous = $env:ET_NETWORK_SECRET
try {
    $env:ET_NETWORK_SECRET = (Get-Content -LiteralPath $secretPath -Raw).Trim()
    Start-Process -FilePath $exe -ArgumentList $args -WorkingDirectory (Split-Path $exe) -WindowStyle Hidden
} finally {
    $env:ET_NETWORK_SECRET = $previous
}
Write-Host '[PASS] EasyTier start requested'

