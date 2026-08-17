[CmdletBinding()]
param([Parameter(Mandatory)][string]$StateRoot)
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$nic = & "$root\Find-PhysicalNetwork.ps1" | Select-Object -First 1
$targets = [System.Collections.Generic.HashSet[string]]::new()
foreach ($ip in @('39.108.52.138', '211.159.178.231', '47.115.208.211', '43.228.79.100')) { $null = $targets.Add($ip) }
try {
    $txt = Resolve-DnsName -Name 'stun.easytier.cn' -Type TXT -ErrorAction Stop
    foreach ($record in $txt.Strings) {
        foreach ($host in ([regex]::Matches($record, '(?i)(?:[a-z0-9-]+\.)+[a-z]{2,}'))) {
            try { (Resolve-DnsName -Name $host.Value -Type A -ErrorAction Stop).IPAddress | ForEach-Object { $null = $targets.Add($_) } } catch {}
        }
        foreach ($ip in ([regex]::Matches($record, '\b(?:\d{1,3}\.){3}\d{1,3}\b'))) { $null = $targets.Add($ip.Value) }
    }
} catch { Write-Warning 'STUN TXT lookup failed; using fallback targets.' }
$routes = @()
foreach ($ip in $targets) {
    $prefix = "$ip/32"
    $existing = Get-NetRoute -DestinationPrefix $prefix -ErrorAction SilentlyContinue
    $same = $existing | Where-Object { $_.InterfaceIndex -eq $nic.InterfaceIndex -and $_.NextHop -eq $nic.Gateway }
    if (-not $same -and $existing) {
        Write-Warning "Route already exists for $prefix outside the selected physical path; leaving it unchanged."
    } elseif (-not $same) {
        New-NetRoute -DestinationPrefix $prefix -InterfaceIndex $nic.InterfaceIndex -NextHop $nic.Gateway -RouteMetric 1 -PolicyStore ActiveStore | Out-Null
    }
    $routes += [pscustomobject]@{ Target = $ip; Prefix = $prefix; InterfaceIndex = $nic.InterfaceIndex; Gateway = $nic.Gateway }
}
$routes | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $StateRoot 'routes.json') -Encoding utf8
Write-Host "[PASS] Physical bypass routes prepared: $($routes.Count)"
