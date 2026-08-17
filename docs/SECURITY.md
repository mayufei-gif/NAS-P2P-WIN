# Security

Never commit the EasyTier network secret. The repository contains only
placeholders and public bootstrap metadata.

The setup script writes the secret to `%USERPROFILE%\.easytier_secret`, removes
inherited ACLs, and does not pass it in the EasyTier command line. Review local
process arguments and logs before sharing diagnostics.

The default scripts do not disable the firewall, reset Winsock/IP, change the
default gateway, enable ICS, modify Tailscale, modify WireGuard, or delete NAS
containers.

Public relay/bootstrap endpoints are untrusted infrastructure. Use a private
network name and a high-entropy secret. For stronger relay identity checking,
add EasyTier secure-mode/public-key pinning only after testing the exact
versioned configuration.

