[CmdletBinding()]
param([string]$StateRoot = 'C:\ProgramData\EasyTier-P2P')
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
& "$root\Fix-EasyTierRoutes.ps1" -StateRoot $StateRoot
& "$root\Start-EasyTier.ps1" -StateRoot $StateRoot
& "$root\Test-P2P.ps1" -StateRoot $StateRoot

