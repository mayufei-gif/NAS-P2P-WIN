# NAS-P2P-WIN

Windows + Surfshark + EasyTier P2P + NAS + Tailscale fallback.

This repository turns the reviewed `ET-P2P-20260816` design into a repeatable,
reviewable multi-platform deployment. It does not replace Tailscale, change the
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

## Design Boundary

- Windows EasyTier is pinned to `2.6.4-8428a89d`.
- The Linux-side role can be either the NAS host Docker node or a separate KVM
  Ubuntu/Debian VM. These are separate deployment paths.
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

## Platform Quick Start

Windows 10/11:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Windows 7 SP1 x64:

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\windows-legacy\setup-win7.ps1
```

For the Win7 file-transfer use case, Surfshark is not required. The intended
path is only:

```text
Win7 EasyTier virtual IP -> NAS EasyTier 10.201.0.3 -> SSH/SFTP
```

Use `ssh`/`scp` if an SSH client is already installed, or an SSH/SFTP client
such as PuTTY/PSCP. Do not use the Windows 10/11 Surfshark Bypasser step on
Win7.

Ubuntu/Debian:

```bash
sudo ./linux/setup-linux.sh
```

All adapters target the same NAS `10.201.0.3` and produce the same final
command: `ssh nas-et` when OpenSSH is available. On Win7 without OpenSSH, use
PuTTY/PSCP with host `10.201.0.3`, port `22`, and the configured NAS user.
Platform-specific installation and event mechanisms are documented in
[`docs/PLATFORMS.md`](docs/PLATFORMS.md).

## Repository Scope

`setup.ps1` installs/configures the Windows side and pauses for Surfshark.
`repair.ps1` performs one repair attempt and exits.
`status.ps1` reports observed state without calling it READY unless P2P,
UDP, and SSH checks pass.
`uninstall.ps1` removes only project-owned state by default.

NAS Docker rebuild examples are documentation only. Do not rebuild the
existing NAS container unless you have a backup and an explicit rollback plan.
The KVM Linux adapter is a template until the actual VM is inspected and
tested.

## Security

The network secret is never stored in the repository, command-line arguments,
logs, examples, or generated SSH config. Use a private secret file or secure
interactive input. Review `docs/SECURITY.md` before sharing a deployment.

## Verification Boundary

The repository contains automation and local static checks. A clean clone
cannot honestly prove the live NAS peer state, P2P path, reboot behavior, or
file-transfer throughput without executing the tests against the real NAS.
Those checks are reported as `NOT_RUN` until performed.
