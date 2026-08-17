# Architecture

```text
Windows EasyTier DHCP client
        |
        | P2P UDP preferred
        | relay fallback allowed
        |
NAS EasyTier 10.201.0.3
        |
        +-- optional proxy: 192.168.86.0/24
```

Surfshark continues to carry ordinary Internet traffic. EasyTier bootstrap,
STUN, and known NAS endpoint targets receive narrow `/32` routes through the
detected physical interface. No default route is replaced.

