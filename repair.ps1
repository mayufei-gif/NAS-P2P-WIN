[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$state = 'C:\ProgramData\EasyTier-P2P'
& "$root\scripts\windows\Repair-P2P.ps1" -StateRoot $state

