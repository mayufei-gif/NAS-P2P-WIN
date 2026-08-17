[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$excluded = 'Tailscale|Surfshark|OpenVPN|WireGuard|Wintun|TAP|Hyper-V|VMware|VirtualBox|Docker|WSL|Loopback|EasyTier'
$items = foreach ($adapter in Get-NetAdapter) {
    if ($adapter.Status -ne 'Up' -or -not $adapter.HardwareInterface) { continue }
    if ($adapter.InterfaceDescription -match $excluded -or $adapter.Name -match $excluded) { continue }
    $cfg = Get-NetIPConfiguration -InterfaceIndex $adapter.ifIndex -ErrorAction SilentlyContinue
    $ip = $cfg.IPv4Address | Select-Object -First 1
    $gw = $cfg.IPv4DefaultGateway | Select-Object -First 1
    if ($ip -and $gw) {
        [pscustomobject]@{
            Name = $adapter.Name
            InterfaceIndex = $adapter.ifIndex
            IPv4 = $ip.IPAddress
            Gateway = $gw.NextHop
            Metric = (Get-NetIPInterface -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4).InterfaceMetric
        }
    }
}
if (-not $items) { throw 'No physical IPv4 interface with a default gateway was found.' }
$items | Sort-Object Metric

