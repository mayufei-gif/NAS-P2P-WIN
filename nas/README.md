# NAS Ready

The verified NAS node is a single long-running Docker container:

- Virtual IP: `10.201.0.3`
- Network: `ET-P2P-20260816`
- Image used in the verified environment: `easytier-local:2.6.4-working`
- Keep the existing container unless an explicit rebuild is approved.
- Persist configuration under `/volume1/docker/easytier/`.

New Windows clients use the same network name and secret. They must obtain a
unique EasyTier DHCP address; the NAS does not need one container per client.

