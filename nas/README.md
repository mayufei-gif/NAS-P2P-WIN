# NAS Deployment Boundary

The repository contains two different Linux-side deployment paths. They must
not be treated as interchangeable:

1. **NAS host Docker path**
   - Intended for the UGREEN NAS host.
   - Existing Tailscale Docker remains untouched.
   - EasyTier state is isolated under `/volume1/docker/easytier/`.
   - The example uses `network_mode: host`, `/dev/net/tun`, `NET_ADMIN`, and
     `NET_RAW`; it does not default to `privileged`.
   - `nas/docker-compose.yml.example` is a deployment template, not proof that
     the current NAS container is running or that P2P has been verified.

2. **KVM Ubuntu/Debian VM path**
   - Intended for a separate Ubuntu/Debian virtual machine with systemd.
   - Uses `linux/setup-linux.sh` and a native systemd service inside the VM.
   - The VM needs its own network interface, routing, firewall, SSH identity,
     and outbound UDP/TCP reachability.
   - It does not configure the NAS Docker host, the NAS LAN route, or the
     existing Tailscale container automatically.

The earlier low-latency notes were written for the NAS Docker path and must
not be used as evidence for the KVM VM path. The KVM path remains
`IMPLEMENTATION_TEMPLATE` until it is tested on the actual VM.

Common target values:

- EasyTier virtual IP: `10.201.0.3`
- Network: `ET-P2P-20260816`
- Keep the existing Tailscale service unless an explicit change is approved.
- New Windows clients use the same network name and secret and obtain a
  unique EasyTier DHCP address.
