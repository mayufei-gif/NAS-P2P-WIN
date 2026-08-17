[CmdletBinding()]
param([switch]$RemoveEasyTier, [switch]$RemoveSecret)
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
& "$root\scripts\windows\Remove-Configuration.ps1" -RemoveEasyTier:$RemoveEasyTier -RemoveSecret:$RemoveSecret

