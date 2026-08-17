#!/usr/bin/env bash
set -u
echo "===== EasyTier Linux ====="
command -v /opt/easytier-p2p/easytier-core >/dev/null && /opt/easytier-p2p/easytier-core --version || echo "Version: NOT_INSTALLED"
systemctl --no-pager --full status easytier-p2p.service 2>/dev/null | sed -n '1,12p'
echo "===== NAS ====="
ping -c 3 -W 2 10.201.0.3 || true
timeout 5 bash -c '</dev/tcp/10.201.0.3/22' 2>/dev/null && echo "TCP22: PASS" || echo "TCP22: FAIL"
echo "===== Routes ====="
ip route show | grep -E '39\.108\.52\.138|211\.159\.178\.231|47\.115\.208\.211|43\.228\.79\.100' || true
echo "Periodic Polling: NONE"

