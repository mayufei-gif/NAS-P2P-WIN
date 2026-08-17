# KVM Linux VM Adapter

This adapter targets a separate Ubuntu/Debian KVM virtual machine. It is not
the NAS Docker deployment and must not be used to infer the state of the NAS
host.

```bash
git clone https://github.com/mayufei-gif/NAS-P2P-WIN.git
cd NAS-P2P-WIN
sudo ./linux/setup-linux.sh
```

The installer pins EasyTier `v2.6.4`, stores the secret in root-only state,
creates `easytier-p2p.service`, and optionally installs a NetworkManager
dispatcher inside the VM.

Before using this adapter on the actual VM, verify:

- the VM identity and management SSH path;
- the physical or virtual uplink interface and gateway;
- the VM firewall and outbound TCP/UDP policy;
- whether the VM is itself behind NAT or another VPN;
- whether `10.201.0.3` is the intended EasyTier peer rather than a Docker
  container address on another namespace.

No KVM VM runtime result is claimed by this repository.

If the physical interface cannot be distinguished from a VPN route, set these
before installation:

```bash
sudo ET_PHYSICAL_IFACE=wlan0 ET_PHYSICAL_GATEWAY=192.168.1.1 ./linux/setup-linux.sh
```

Linux Surfshark has no Windows-style application Bypasser in this adapter.
Only bootstrap/STUN/known endpoint `/32` routes are added to the detected
physical path. The default route is not changed.
