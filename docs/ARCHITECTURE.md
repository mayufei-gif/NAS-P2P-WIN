# Architecture

The client and server roles are independent of the Linux deployment location,
but the network path is different:

```text
Option A: NAS host Docker
Windows EasyTier DHCP client
        |
        | P2P UDP preferred; relay fallback allowed
        |
NAS host -> EasyTier Docker -> 10.201.0.3
        |
        +-- optional proxy: 192.168.86.0/24

Option B: KVM Ubuntu/Debian VM
Windows EasyTier DHCP client
        |
        | P2P UDP preferred; relay fallback allowed
        |
KVM VM -> native EasyTier systemd service -> 10.201.0.3
```

Option A and Option B require separate runtime validation. A successful
Docker-host test does not validate the KVM VM route, NAT behavior, firewall,
or P2P path.

Surfshark continues to carry ordinary Internet traffic. EasyTier bootstrap,
STUN, and known NAS endpoint targets receive narrow `/32` routes through the
detected physical interface. No default route is replaced.
