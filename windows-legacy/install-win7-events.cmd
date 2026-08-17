@echo off
setlocal
set "ROOT=%~dp0"
set "PS=powershell.exe -NoProfile -ExecutionPolicy Bypass -File"
schtasks /Create /TN "EasyTier-P2P-Win7-Logon" /SC ONLOGON /RL HIGHEST /TR "%PS% \"%ROOT%repair-win7.ps1\"" /F >nul
schtasks /Create /TN "EasyTier-P2P-Win7-Unlock" /SC ONEVENT /EC Security /MO "*[System[(EventID=4801)]]" /RL HIGHEST /TR "%PS% \"%ROOT%repair-win7.ps1\"" /F >nul
echo [PASS] Win7 Logon and SessionUnlock tasks installed
endlocal

