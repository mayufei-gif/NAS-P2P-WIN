[CmdletBinding()]
param([Parameter(Mandatory)][string]$StateRoot)
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$version = '2.6.4-8428a89d'
$exe = 'C:\Program Files\EasyTier\easytier-core.exe'
$cli = 'C:\Program Files\EasyTier\easytier-cli.exe'
if (Test-Path -LiteralPath $exe) {
    $detected = (& $exe --version 2>$null | Select-Object -First 1)
    if ($detected -notmatch [regex]::Escape($version)) { throw "EasyTier version mismatch. Expected $version, found $detected" }
    Write-Host '[PASS] EasyTier installed'
    return
}
New-Item -ItemType Directory -Force -Path (Split-Path $exe) | Out-Null
$url = 'https://github.com/EasyTier/EasyTier/releases/download/v2.6.4/easytier-windows-x86_64-v2.6.4.zip'
$zip = Join-Path $env:TEMP 'easytier-v2.6.4.zip'
$tmp = Join-Path $env:TEMP 'easytier-v2.6.4-extract'
Invoke-WebRequest -Uri $url -OutFile $zip
Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
$found = Get-ChildItem -LiteralPath $tmp -Recurse -File | Where-Object Name -in @('easytier-core.exe','easytier-cli.exe')
if (-not $found) { throw 'EasyTier release archive did not contain expected binaries.' }
Copy-Item -LiteralPath ($found | Where-Object Name -eq 'easytier-core.exe').FullName -Destination $exe -Force
Copy-Item -LiteralPath ($found | Where-Object Name -eq 'easytier-cli.exe').FullName -Destination $cli -Force
if ((& $exe --version 2>$null | Select-Object -First 1) -notmatch [regex]::Escape($version)) { throw 'Downloaded binary failed pinned version check.' }
Write-Host '[PASS] EasyTier installed'
