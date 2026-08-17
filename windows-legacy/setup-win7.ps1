[CmdletBinding()]
param([string]$SecretFile)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$sshExe = Get-Command ssh.exe -ErrorAction SilentlyContinue
$os = Get-WmiObject Win32_OperatingSystem
if ($os.Caption -notmatch 'Windows 7' -or $os.ServicePackMajorVersion -lt 1) { throw 'Windows 7 SP1 is required.' }
foreach ($kb in @('KB3063858','KB4474419')) {
    if (-not (Get-HotFix -Id $kb -ErrorAction SilentlyContinue)) { throw "$kb is required." }
}
$exe = 'C:\Program Files\EasyTier\easytier-core.exe'
if (-not (Test-Path $exe)) { throw "Place EasyTier v2.6.4 at $exe before running this adapter." }
$secretPath = Join-Path $env:USERPROFILE '.easytier_secret'
if ($SecretFile) { $secret = (Get-Content $SecretFile -Raw).Trim() }
elseif (Test-Path $secretPath) { $secret = (Get-Content $secretPath -Raw).Trim() }
else { $secret = Read-Host 'Enter the 64-character EasyTier secret' }
if ($secret -notmatch '^[0-9a-fA-F]{64}$') { throw 'Secret must be 64 hexadecimal characters.' }
Set-Content $secretPath $secret -NoNewline -Encoding ascii
& icacls.exe $secretPath /inheritance:r /grant:r "$env:USERNAME:(R)" | Out-Null

$cfg = Get-WmiObject Win32_NetworkAdapterConfiguration -Filter "IPEnabled=TRUE" |
    Where-Object { $_.DefaultIPGateway -and $_.IPAddress } |
    Select-Object -First 1
if (-not $cfg) { throw 'No IPv4 adapter with a gateway was detected.' }
$gateway = $cfg.DefaultIPGateway[0]
$iface = $cfg.InterfaceIndex
foreach ($ip in @('39.108.52.138','211.159.178.231','47.115.208.211','43.228.79.100')) {
    & route.exe ADD "$ip" MASK 255.255.255.255 $gateway METRIC 1 IF $iface | Out-Null
}

$old = if (Test-Path "$env:USERPROFILE\.ssh\config") { Get-Content "$env:USERPROFILE\.ssh\config" -Raw } else { '' }
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ssh" | Out-Null
$old = [regex]::Replace($old, '(?ms)^# BEGIN NAS-EASYTIER-P2P\r?\n.*?^# END NAS-EASYTIER-P2P\r?\n?', '')
$sshConfig = $old.TrimEnd() + "`r`n`r`n" + @"
# BEGIN NAS-EASYTIER-P2P
Host nas-et
    HostName 10.201.0.3
    User yma648692gmail.com
    ConnectTimeout 10
    ServerAliveInterval 15
    ServerAliveCountMax 4
# END NAS-EASYTIER-P2P
"@
Set-Content "$env:USERPROFILE\.ssh\config" $sshConfig -Encoding utf8
if ($sshExe) {
    Write-Host '[PASS] OpenSSH detected; alias nas-et configured'
} else {
    Write-Warning 'OpenSSH ssh.exe not found. EasyTier setup continues; use PuTTY/PSCP or install an SSH client separately.'
}

$configPath = Join-Path $env:ProgramData 'EasyTier-P2P\win7-client.toml'
New-Item -ItemType Directory -Force (Split-Path $configPath) | Out-Null
@'
dhcp = true
listeners = ["tcp://0.0.0.0:11010", "udp://0.0.0.0:11010"]
stun_servers = ["txt:stun.easytier.cn"]

[network_identity]
network_name = "ET-P2P-20260816"
network_secret = "${ET_NETWORK_SECRET}"

[[peer]]
uri = "tcp://39.108.52.138:11010"

[flags]
private_mode = true
latency_first = true
enable_exit_node = false
p2p_only = false
disable_p2p = false
'@ | Set-Content -LiteralPath $configPath -Encoding utf8
Set-Item -Path Env:ET_NETWORK_SECRET -Value $secret
if (-not (Get-Process easytier-core -ErrorAction SilentlyContinue)) {
    Start-Process $exe @('-d','-c',$configPath)
}
& "$root\install-win7-events.cmd"
Write-Host '[PASS] Win7 adapter configured; inspect EasyTier peer for p2p/udp'
