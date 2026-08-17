$ErrorActionPreference = 'Continue'
$cfg = Get-WmiObject Win32_NetworkAdapterConfiguration -Filter "IPEnabled=TRUE" |
    Where-Object { $_.DefaultIPGateway -and $_.IPAddress } | Select-Object -First 1
if ($cfg) {
    foreach ($ip in @('39.108.52.138','211.159.178.231','47.115.208.211','43.228.79.100')) {
        & route.exe ADD "$ip" MASK 255.255.255.255 $cfg.DefaultIPGateway[0] METRIC 1 IF $cfg.InterfaceIndex | Out-Null
    }
}
if (-not (Get-Process easytier-core -ErrorAction SilentlyContinue)) {
    $configPath = Join-Path $env:ProgramData 'EasyTier-P2P\win7-client.toml'
    $secretPath = Join-Path $env:USERPROFILE '.easytier_secret'
    if ((Test-Path -LiteralPath $configPath) -and (Test-Path -LiteralPath $secretPath)) {
        $env:ET_NETWORK_SECRET = (Get-Content -LiteralPath $secretPath -Raw).Trim()
        Start-Process 'C:\Program Files\EasyTier\easytier-core.exe' @('-d','-c',$configPath)
    }
}
