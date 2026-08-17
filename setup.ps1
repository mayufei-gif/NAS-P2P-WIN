[CmdletBinding()]
param(
    [string]$SecretFile,
    [switch]$SkipSurfsharkPrompt,
    [switch]$SkipEvents
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$StateRoot = 'C:\ProgramData\EasyTier-P2P'
$SecretPath = Join-Path $env:USERPROFILE '.easytier_secret'

function Fail([string]$Message) { throw "[FAIL] $Message" }
function Assert-Admin {
    $p = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Fail 'Run PowerShell as Administrator.'
    }
}
function Read-Secret {
    if ($SecretFile) {
        if (-not (Test-Path -LiteralPath $SecretFile)) { Fail "Secret file not found: $SecretFile" }
        $value = (Get-Content -LiteralPath $SecretFile -Raw).Trim()
    } elseif (Test-Path -LiteralPath $SecretPath) {
        $value = (Get-Content -LiteralPath $SecretPath -Raw).Trim()
    } else {
        $secure = Read-Host 'Enter the 64-character EasyTier network secret' -AsSecureString
        $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
        try { $value = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
        finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
    }
    if ($value -notmatch '^[0-9a-fA-F]{64}$') { Fail 'Secret must be exactly 64 hexadecimal characters.' }
    Set-Content -LiteralPath $SecretPath -Value $value -NoNewline -Encoding ascii
    & icacls.exe $SecretPath /inheritance:r /grant:r "$env:USERNAME:(R)" | Out-Null
}

Assert-Admin
New-Item -ItemType Directory -Force -Path $StateRoot, (Join-Path $StateRoot 'logs'), (Join-Path $StateRoot 'config') | Out-Null
Read-Secret
if (-not (Get-Command ssh.exe -ErrorAction SilentlyContinue)) { Fail 'OpenSSH Client (ssh.exe) is required.' }
& "$RepoRoot\scripts\windows\Install-EasyTier.ps1" -StateRoot $StateRoot
& "$RepoRoot\scripts\windows\Fix-EasyTierRoutes.ps1" -StateRoot $StateRoot
if (-not $SkipSurfsharkPrompt) {
    & "$RepoRoot\scripts\windows\Configure-Surfshark.ps1"
    Read-Host 'After completing the Surfshark Bypasser step, press Enter to continue'
}
& "$RepoRoot\scripts\windows\Configure-SSH.ps1" -NasIp '10.201.0.3' -NasUser 'yma648692gmail.com'
& "$RepoRoot\scripts\windows\Start-EasyTier.ps1" -StateRoot $StateRoot
if (-not $SkipEvents) { & "$RepoRoot\scripts\windows\Install-EventTasks.ps1" -RepoRoot $RepoRoot }
& "$RepoRoot\scripts\windows\Test-P2P.ps1" -StateRoot $StateRoot
Write-Host 'Next command: ssh nas-et'

