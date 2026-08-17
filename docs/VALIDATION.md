# Validation Record

This record separates official documentation evidence from local static
validation and real-device runtime validation.

## Official Evidence

- EasyTier upstream README documents shared public nodes, NAT traversal, P2P
  preference, relay fallback, and the requirement that nodes use the same
  network name and secret.
- EasyTier upstream v2.6.4 release assets include Windows x86_64, Linux
  x86_64/aarch64/armv7, macOS x86_64/aarch64 archives, and the published
  container image.
- EasyTier v2.6.4 source configuration uses TOML sections such as
  `[network_identity]`, `[[peer]]`, `[[proxy_network]]`, and `[flags]`.
  Its config loader supports environment-variable expansion in config files.
- The repository therefore starts EasyTier with `-c <config-file>` and keeps
  the secret in a local protected file plus process environment, rather than
  placing it in command-line arguments.

Official references:

- https://github.com/EasyTier/EasyTier
- https://github.com/EasyTier/EasyTier/releases/tag/v2.6.4
- https://easytier.cn/en/guide/download.html
- https://github.com/EasyTier/EasyTier/pkgs/container/easytier

## Local Static Validation

Passed on the repository working tree:

- PowerShell parser check for all `.ps1` files.
- `tests/Static-Checks.ps1`.
- `git diff --check`.
- No default-route replacement markers.
- No periodic polling markers.
- No `--bind-device`, `--manual-routes`, or `--disable-quic-input` usage in
  the revised adapters.
- No committed 64-character network secret.
- Docker NAS and KVM Linux VM paths are documented as separate ownership and
  validation domains.

## Not Proven Here

The following require execution on the actual machines and are not claimed:

- KVM VM interface, gateway, firewall, NAT, and systemd runtime state.
- NAS Docker TUN, capabilities, host networking, and existing container state.
- Windows 10/11 or Windows 7 P2P success, relay selection, SSH/SFTP
  stability, throughput, reboot persistence, or Surfshark Bypasser behavior.
- macOS launchd, VPN split routing, or runtime P2P.

The old low-latency Docker-host result must not be used as evidence for the
KVM VM path.
