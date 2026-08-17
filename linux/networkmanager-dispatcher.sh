#!/usr/bin/env bash
set -u
case "${2:-}" in
  up|vpn-up|dhcp4-change|connectivity-change)
    /usr/bin/env bash /opt/easytier-p2p/repair-linux.sh >/var/log/easytier-p2p/dispatcher.log 2>&1 || true
    ;;
esac
