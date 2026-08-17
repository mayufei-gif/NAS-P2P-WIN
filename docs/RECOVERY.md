# Recovery

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

By default this removes only project-owned routes, task, SSH block, and
EasyTier process. It does not uninstall EasyTier, Surfshark, Tailscale, or
WireGuard. Use `-RemoveEasyTier` or `-RemoveSecret` only when explicitly
intended.

Tailscale fallback remains:

```powershell
ssh yma648692gmail.com@100.78.3.45
```

