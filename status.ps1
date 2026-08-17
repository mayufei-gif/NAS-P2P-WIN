[CmdletBinding()]
param()
$ErrorActionPreference = 'Continue'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
& "$root\scripts\windows\Test-P2P.ps1" -StateRoot 'C:\ProgramData\EasyTier-P2P' -StatusOnly

