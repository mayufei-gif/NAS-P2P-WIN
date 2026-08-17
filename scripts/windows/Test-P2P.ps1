[CmdletBinding()]
param([Parameter(Mandatory)][string]$StateRoot, [switch]$StatusOnly)
$ErrorActionPreference = 'Continue'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$cli = 'C:\Program Files\EasyTier\easytier-cli.exe'
Write-Host '===== EasyTier ====='
if (Test-Path -LiteralPath $cli) {
    Write-Host ("Version: " + (& $cli --version 2>$null | Select-Object -First 1))
    & $cli node 2>&1
    & $cli peer 2>&1
} else { Write-Host 'Version: NOT_INSTALLED' }
Write-Host '===== NAS ====='
$ping = Test-Connection -ComputerName 10.201.0.3 -Count 3 -Quiet
$tcp = Test-NetConnection -ComputerName 10.201.0.3 -Port 22 -InformationLevel Quiet
Write-Host "Ping: $ping"
Write-Host "TCP22: $tcp"
Write-Host '===== Automation ====='
$task = Get-ScheduledTask -TaskName 'EasyTier-P2P-Startup' -ErrorAction SilentlyContinue
Write-Host "EventTask: $([bool]$task)"
Write-Host 'Periodic Polling: NONE'
if ($ping -and $tcp) { Write-Host 'Result: PARTIAL_READY (inspect peer for p2p/udp)' } else { Write-Host 'Result: NOT_READY' }

