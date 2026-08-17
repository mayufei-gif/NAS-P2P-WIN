[CmdletBinding()]
param()
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$detected = Get-Service -Name 'Surfshark Service' -ErrorAction SilentlyContinue
if (-not $detected) { Write-Host '[INFO] Surfshark not detected'; return }
Write-Host ''
Write-Host '需要手工完成 Surfshark 设置' -ForegroundColor Yellow
Write-Host 'Surfshark -> Settings -> VPN Settings -> Bypasser -> Bypass VPN'
Write-Host '加入: C:\Program Files\EasyTier\easytier-core.exe'
Write-Host '不要由本脚本关闭 Surfshark、修改 protocol、关闭 Kill Switch 或删除网卡。'

