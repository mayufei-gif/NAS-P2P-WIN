[CmdletBinding()]
param([Parameter(Mandatory)][string]$NasIp, [Parameter(Mandatory)][string]$NasUser)
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$path = Join-Path $env:USERPROFILE '.ssh\config'
New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
$old = if (Test-Path -LiteralPath $path) { Get-Content -LiteralPath $path -Raw } else { '' }
$begin = '# BEGIN NAS-EASYTIER-P2P'
$end = '# END NAS-EASYTIER-P2P'
$block = @"
$begin
Host nas-et
    HostName $NasIp
    User $NasUser
    ConnectTimeout 10
    ServerAliveInterval 15
    ServerAliveCountMax 4
    TCPKeepAlive yes
$end
"@
$pattern = '(?ms)^# BEGIN NAS-EASYTIER-P2P\r?\n.*?^# END NAS-EASYTIER-P2P\r?\n?'
$new = if ($old -match $pattern) { [regex]::Replace($old, $pattern, $block) } else { $old.TrimEnd() + "`r`n`r`n" + $block }
Set-Content -LiteralPath $path -Value $new -Encoding utf8
Write-Host '[PASS] ssh alias = nas-et'

