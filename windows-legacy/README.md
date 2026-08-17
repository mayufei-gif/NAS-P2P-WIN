# Windows 7 Legacy Adapter

## Intended Use

This adapter is primarily for moving files from Windows 7 to the NAS over
EasyTier and SSH/SFTP. Surfshark is not part of the Win7 design and is not
required.

The data path is:

```text
Win7 -> EasyTier virtual network -> NAS 10.201.0.3 -> SSH/SFTP
```

Use an already available `ssh`/`scp` client, or PuTTY/PSCP. The adapter does
not require changing the Win7 default gateway.

## Compatibility Status

Windows 7 SP1 x64 is a conditional target. The repository provides a
configuration adapter, but actual EasyTier TUN initialization, UDP P2P,
relay fallback, sustained SFTP throughput, and reboot recovery must still be
tested on the target Win7 machine.

Surfshark coexistence is outside this adapter's scope.
