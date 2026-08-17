#!/usr/bin/env bash
set -Eeuo pipefail
STATE="${ET_STATE:-/var/lib/easytier-p2p}"
[[ "${EUID}" -eq 0 ]] || { echo "[FAIL] Run with sudo."; exit 1; }
[[ -f "${STATE}/physical_iface" && -f "${STATE}/physical_gateway" ]] || {
  echo "[FAIL] Linux adapter has not been installed."; exit 1;
}
iface="$(cat "${STATE}/physical_iface")"
gateway="$(cat "${STATE}/physical_gateway")"
targets=(39.108.52.138 211.159.178.231 47.115.208.211 43.228.79.100)
if command -v dig >/dev/null; then
  while read -r token; do
    [[ "${token}" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] && targets+=("${token}")
  done < <(dig +short TXT stun.easytier.cn | tr '"' ' ' | tr ' ' '\n')
fi
mkdir -p "${STATE}"
for ip in "${targets[@]}"; do
  [[ "${ip}" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || continue
  if ip route show "${ip}/32" | grep -q .; then
    continue
  fi
  ip route add "${ip}/32" via "${gateway}" dev "${iface}" metric 1 2>/dev/null || \
    echo "[WARN] Could not add physical route for ${ip}/32; existing route left unchanged."
done
[[ "${1:-}" == "--install-state" ]] || systemctl try-restart easytier-p2p.service 2>/dev/null || true
echo "[PASS] One-shot Linux route repair completed"

