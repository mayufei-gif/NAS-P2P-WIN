# Common Contract

All platform adapters implement the same contract:

- Network: `ET-P2P-20260816`
- NAS EasyTier address: `10.201.0.3`
- Bootstrap: `tcp://39.108.52.138:11010`
- Client address: EasyTier DHCP, never hard-coded
- P2P: preferred
- Relay: allowed fallback
- Default Internet route: never replaced
- Secret: local file or environment only, never committed
- SSH alias: `nas-et`
- Recovery: startup/login/network event, one-shot execution, no periodic poll

Platform code may differ in how it installs binaries, finds the physical
interface, adds narrow routes, and registers events. It must not change the
NAS design or network identity.

