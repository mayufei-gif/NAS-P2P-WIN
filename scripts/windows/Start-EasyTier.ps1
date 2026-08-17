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
$config = Join-Path $StateRoot 'config\client.toml'
$template = @'
dhcp = true
listeners = ["tcp://0.0.0.0:11010", "udp://0.0.0.0:11010"]
stun_servers = ["txt:stun.easytier.cn"]
file_logger = { dir = "${ET_LOG_DIR}" }

[network_identity]
network_name = "${ET_NETWORK_NAME}"
network_secret = "${ET_NETWORK_SECRET}"

[[peer]]
uri = "${ET_BOOTSTRAP}"

[flags]
private_mode = true
latency_first = true
enable_exit_node = false
p2p_only = false
disable_p2p = false
'@
$previous = $env:ET_NETWORK_SECRET
try {
    $env:ET_NETWORK_SECRET = (Get-Content -LiteralPath $secretPath -Raw).Trim()
    $env:ET_NETWORK_NAME = 'ET-P2P-20260816'
    $env:ET_BOOTSTRAP = 'tcp://39.108.52.138:11010'
    $env:ET_LOG_DIR = $log
    New-Item -ItemType Directory -Force -Path (Split-Path $config) | Out-Null
    Set-Content -LiteralPath $config -Value $template -Encoding utf8
    Start-Process -FilePath $exe -ArgumentList @('-d', '-c', $config) -WorkingDirectory (Split-Path $exe) -WindowStyle Hidden
} finally {
    $env:ET_NETWORK_SECRET = $previous
    Remove-Item Env:ET_NETWORK_NAME,Env:ET_BOOTSTRAP,Env:ET_LOG_DIR -ErrorAction SilentlyContinue
}
Write-Host '[PASS] EasyTier start requested'
