# NAS-P2P-WIN

Windows + Surfshark + EasyTier P2P + NAS + Tailscale fallback.

This repository turns the verified `ET-P2P-20260816` setup into a repeatable,
reviewable Windows deployment. It does not replace Tailscale, change the
Windows default gateway, install a VM, or modify NAS Docker automatically.

## Quick Start

```powershell
git clone https://github.com/mayufei-gif/NAS-P2P-WIN.git
cd NAS-P2P-WIN
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Run PowerShell as Administrator. Provide the existing 64-character hex
network secret with `-SecretFile` or enter it interactively. Never commit or
send the secret.

If Surfshark is installed, setup pauses for this manual step:

`Surfshark -> Settings -> VPN Settings -> Bypasser -> Bypass VPN`

Add:

`C:\Program Files\EasyTier\easytier-core.exe`

Keep Surfshark Kill Switch behavior unchanged unless you explicitly verify it
manually. The script never disables Surfshark, Tailscale, WireGuard, or the
Windows firewall.

After setup:

```powershell
.\status.ps1
ssh nas-et
```

## Design

- Windows EasyTier is pinned to `2.6.4-8428a89d`.
- NAS remains one long-running Docker node at `10.201.0.3`.
- Windows clients use EasyTier DHCP; the NAS keeps its fixed address.
- P2P is preferred. Relay fallback is allowed; `--p2p-only` is not used.
- Only EasyTier routes are managed. No `0.0.0.0/0`, `0.0.0.0/1`, or
  `128.0.0.0/1` route is changed.
- STUN and bootstrap endpoint `/32` routes are bound to the detected physical
  interface and gateway, avoiding Surfshark's OpenVPN DCO path.
- Repair is one-shot. There is no watchdog, timer, repetition interval, or
  periodic polling.
- Scheduled tasks use Logon and SessionUnlock triggers only, under the
  installing user so the secret file and SSH profile remain available.
- Tailscale remains the fallback path:
  `ssh yma648692gmail.com@100.78.3.45`

## Repository Scope

`setup.ps1` installs/configures the Windows side and pauses for Surfshark.
`repair.ps1` performs one repair attempt and exits.
`status.ps1` reports observed state without calling it READY unless P2P,
UDP, and SSH checks pass.
`uninstall.ps1` removes only project-owned state by default.

NAS rebuild examples are documentation only. Do not rebuild the verified NAS
container unless you have a backup and an explicit rollback plan.

## Security

The network secret is never stored in the repository, command-line arguments,
logs, examples, or generated SSH config. Use a private secret file or secure
interactive input. Review `docs/SECURITY.md` before sharing a deployment.

## Verification Boundary

The repository contains automation and local static checks. A clean clone
cannot honestly prove the live NAS peer state, P2P path, reboot behavior, or
file-transfer throughput without executing the tests against the real NAS.
Those checks are reported as `NOT_RUN` until performed.
