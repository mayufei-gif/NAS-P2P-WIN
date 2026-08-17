# macOS Adapter

macOS can join the same EasyTier network with the same contract:

- Network: `ET-P2P-20260816`
- Bootstrap: `tcp://39.108.52.138:11010`
- DHCP client address
- NAS: `10.201.0.3`
- SSH alias: `nas-et`

This repository does not currently claim a fully automated macOS installer.
The production Windows and Linux VPN-bypass paths have different primitives:
macOS VPN split tunneling and launchd behavior must be validated on the target
macOS version before automating route repair.

Manual validation path:

1. Install the pinned EasyTier macOS binary from the official `v2.6.4`
   release.
2. Start it with the common network name, secret, bootstrap, DHCP, and
   `--manual-routes 10.201.0.0/24`.
3. Add only bootstrap/STUN/peer `/32` routes through the physical interface
   after checking `route -n get default`.
4. Add the shared `nas-et` SSH block to `~/.ssh/config`.
5. Verify `easytier-cli peer` reports `p2p` and `udp`, then run `ssh nas-et`.

Do not replace the macOS default route or disable an existing VPN as a
shortcut. A launchd and Network Extension adapter should be added only after
those steps are tested on a real macOS host.

