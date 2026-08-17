# Platform Matrix

| Platform | Adapter | Status |
|---|---|---|
| Windows 10/11 | `setup.ps1` | Baseline implementation |
| Windows 7 SP1 x64 | `windows-legacy/setup-win7.ps1` | Compatibility implementation; requires prerequisite checks |
| Ubuntu/Debian KVM VM | `linux/setup-linux.sh` | Template; actual VM validation required |
| macOS | Manual EasyTier binary + SSH contract | Documentation boundary only |

EasyTier publishes platform-specific binaries and documents Linux systemd
installation. The repository pins the 2.6.4 release family rather than
tracking `latest`. The Linux adapter is specifically for a KVM VM and is not
evidence for the NAS Docker host. Windows 7 must satisfy the release
prerequisites before the legacy adapter is attempted.

The NAS Docker template and the KVM VM adapter have separate ownership:
Docker/TUN/capability checks belong to the NAS host; interface, route,
firewall, NAT, and systemd checks belong to the VM. Do not combine their
results into one deployment claim.

macOS is intentionally not called fully automated here: the project has not
validated a launchd route-repair and VPN-bypass implementation against the
production NAS. A macOS client can use the same network name, secret, bootstrap,
DHCP, and `nas-et` SSH contract, but route automation remains a separate
validation task.
