#!/usr/bin/env bash
set -Eeuo pipefail
[[ "${EUID}" -eq 0 ]] || { echo "[FAIL] Run with sudo."; exit 1; }
systemctl disable --now easytier-p2p.service 2>/dev/null || true
rm -f /etc/NetworkManager/dispatcher.d/90-easytier-p2p
systemctl daemon-reload
rm -rf /etc/easytier-p2p /var/lib/easytier-p2p /var/log/easytier-p2p
rm -f /etc/systemd/system/easytier-p2p.service
echo "[PASS] Linux project configuration removed; secret and binaries require explicit removal"

