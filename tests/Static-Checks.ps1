[CmdletBinding()]
param([string]$Root = (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)))
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$files = Get-ChildItem -LiteralPath $Root -Recurse -File |
    Where-Object { $_.FullName -notlike '*\tests\Static-Checks.ps1' -and $_.FullName -notlike '*\.git\*' -and $_.Extension -in '.ps1','.toml','.json','.sh','.cmd' }
$text = ($files | Get-Content -Raw) -join "`n"
if ($text -match 'et-test-20260816-only-change-later') { throw 'Old test secret found.' }
if ($text -match '(?i)(network-secret\s+|network_secret\s*=\s*)[0-9a-f]{64}') { throw 'Possible real secret found.' }
if ($text -match 'while\s*\(\s*\$true\s*\)|RepetitionInterval|New-ScheduledTaskTrigger.*-Once.*-Repetition') { throw 'Periodic polling marker found.' }
if ($text -match '<UserId>S-1-5-18</UserId>') { throw 'SYSTEM task would not see the user secret or SSH profile.' }
if ($text -match '0\.0\.0\.0/0|0\.0\.0\.0/1|128\.0\.0\.0/1') { throw 'Default route mutation marker found.' }
if ($text -match '--bind-device\s+|--manual-routes|--disable-quic-input') { throw 'Unverified or misused EasyTier CLI option found.' }
if ($text -notmatch 'network_secret\s*=\s*"\$\{ET_NETWORK_SECRET\}"') { throw 'Config-file secret expansion marker missing.' }
Write-Host '[PASS] static security checks'
