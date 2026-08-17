#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PREFIX="${ET_PREFIX:-/opt/easytier-p2p}"
ETC="${ET_ETC:-/etc/easytier-p2p}"
STATE="${ET_STATE:-/var/lib/easytier-p2p}"
LOG="${ET_LOG:-/var/log/easytier-p2p}"
SERVICE="/etc/systemd/system/easytier-p2p.service"
TARGET_HOME="${HOME}"
if [[ -n "${SUDO_USER:-}" ]]; then
  TARGET_HOME="$(getent passwd "${SUDO_USER}" | cut -d: -f6)"
fi
SECRET_FILE="${ET_SECRET_FILE:-${TARGET_HOME}/.easytier_secret}"
VERSION="${ET_EASYTIER_VERSION:-2.6.4}"
NETWORK="${ET_NETWORK_NAME:-ET-P2P-20260816}"
NAS_IP="${ET_NAS_IP:-10.201.0.3}"
NAS_USER="${ET_NAS_USER:-yma648692gmail.com}"
BOOTSTRAP="${ET_BOOTSTRAP:-tcp://39.108.52.138:11010}"

[[ "${EUID}" -eq 0 ]] || { echo "[FAIL] Run with sudo."; exit 1; }
command -v ip >/dev/null || { echo "[FAIL] iproute2 is required."; exit 1; }
command -v systemctl >/dev/null || { echo "[FAIL] systemd is required."; exit 1; }

if [[ -z "${ET_SECRET_VALUE:-}" && ! -f "${SECRET_FILE}" ]]; then
  read -r -s -p "EasyTier 64-character secret: " ET_SECRET_VALUE
  echo
fi
if [[ -n "${ET_SECRET_VALUE:-}" ]]; then
  [[ "${ET_SECRET_VALUE}" =~ ^[0-9a-fA-F]{64}$ ]] || { echo "[FAIL] Secret must be 64 hex characters."; exit 1; }
  install -d -m 700 "$(dirname "${SECRET_FILE}")"
  printf '%s\n' "${ET_SECRET_VALUE}" > "${SECRET_FILE}"
fi
[[ -f "${SECRET_FILE}" ]] || { echo "[FAIL] Secret file not found."; exit 1; }

arch="$(uname -m)"
case "${arch}" in
  x86_64|amd64) asset="easytier-linux-x86_64-v${VERSION}.zip" ;;
  aarch64|arm64) asset="easytier-linux-aarch64-v${VERSION}.zip" ;;
  armv7l|armv7*) asset="easytier-linux-armv7-v${VERSION}.zip" ;;
  *) echo "[FAIL] Unsupported Linux architecture: ${arch}"; exit 1 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
if [[ ! -x "${PREFIX}/easytier-core" ]]; then
  command -v curl >/dev/null || { echo "[FAIL] curl is required for first install."; exit 1; }
  curl --fail --location --retry 2 -o "${tmp}/easytier.zip" \
    "https://github.com/EasyTier/EasyTier/releases/download/v${VERSION}/${asset}"
  command -v unzip >/dev/null || { echo "[FAIL] unzip is required."; exit 1; }
  unzip -q "${tmp}/easytier.zip" -d "${tmp}/extract"
  install -d -m 755 "${PREFIX}"
  install -m 755 "$(find "${tmp}/extract" -type f -name easytier-core | head -n 1)" "${PREFIX}/easytier-core"
  if [[ -f "$(find "${tmp}/extract" -type f -name easytier-cli | head -n 1)" ]]; then
    install -m 755 "$(find "${tmp}/extract" -type f -name easytier-cli | head -n 1)" "${PREFIX}/easytier-cli"
  fi
fi
install -m 755 "${ROOT}/linux/repair-linux.sh" "${PREFIX}/repair-linux.sh"

install -d -m 700 "${ETC}" "${STATE}" "${LOG}"
install -m 600 "${SECRET_FILE}" "${ETC}/secret"
iface="${ET_PHYSICAL_IFACE:-}"
gateway="${ET_PHYSICAL_GATEWAY:-}"
if [[ -z "${iface}" || -z "${gateway}" ]]; then
  route_line="$(ip -4 route get 39.108.52.138 2>/dev/null || true)"
  gateway="$(awk '{for (i=1; i<=NF; i++) if ($i=="via") {print $(i+1); exit}}' <<<"${route_line}")"
  iface="$(awk '{for (i=1; i<=NF; i++) if ($i=="dev") {print $(i+1); exit}}' <<<"${route_line}")"
  case "${iface}" in
    tun*|wg*|tap*|et_*|tailscale*) iface="";;
  esac
fi
[[ -n "${iface}" && -n "${gateway}" ]] || {
  echo "[FAIL] Physical interface/gateway not uniquely detectable."
  echo "       Re-run with ET_PHYSICAL_IFACE and ET_PHYSICAL_GATEWAY."
  exit 1
}
printf '%s\n' "${iface}" > "${STATE}/physical_iface"
printf '%s\n' "${gateway}" > "${STATE}/physical_gateway"

cat > "${ETC}/network.env" <<EOF
ET_NETWORK_SECRET=$(tr -d '\r\n' < "${ETC}/secret")
ET_NETWORK_NAME=${NETWORK}
ET_NAS_IP=${NAS_IP}
ET_NAS_USER=${NAS_USER}
ET_BOOTSTRAP=${BOOTSTRAP}
ET_LOG_DIR=${LOG}
EOF
chmod 600 "${ETC}/network.env"

cat > "${ETC}/client.toml" <<'EOF'
dhcp = true
listeners = ["tcp://0.0.0.0:11010", "udp://0.0.0.0:11010"]
stun_servers = ["txt:stun.easytier.cn"]
file_logger = { dir = "${ET_LOG_DIR}" }

[network_identity]
network_name = "${ET_NETWORK_NAME}"
network_secret = "${ET_NETWORK_SECRET}"

[[peer]]
uri = "${ET_BOOTSTRAP}"

[flags]
private_mode = true
latency_first = true
enable_exit_node = false
p2p_only = false
disable_p2p = false
EOF
chmod 600 "${ETC}/client.toml"

cat > "${SERVICE}" <<EOF
[Unit]
Description=EasyTier NAS P2P
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
EnvironmentFile=${ETC}/network.env
ExecStart=${PREFIX}/easytier-core -d -c ${ETC}/client.toml
Restart=on-failure
RestartSec=5
NoNewPrivileges=false

[Install]
WantedBy=multi-user.target
EOF

"${ROOT}/linux/repair-linux.sh" --install-state
systemctl daemon-reload
systemctl enable --now easytier-p2p.service
if command -v nmcli >/dev/null && [[ -d /etc/NetworkManager/dispatcher.d ]]; then
  install -m 755 "${ROOT}/linux/networkmanager-dispatcher.sh" /etc/NetworkManager/dispatcher.d/90-easytier-p2p
fi

ssh_home="${TARGET_HOME}"
ssh_dir="${ssh_home}/.ssh"
install -d -m 700 "${ssh_dir}"
ssh_config="${ssh_dir}/config"
touch "${ssh_config}"
chmod 600 "${ssh_config}"
sed -i '/^# BEGIN NAS-EASYTIER-P2P$/,/^# END NAS-EASYTIER-P2P$/d' "${ssh_config}"
cat >> "${ssh_config}" <<EOF
# BEGIN NAS-EASYTIER-P2P
Host nas-et
    HostName ${NAS_IP}
    User ${NAS_USER}
    ConnectTimeout 10
    ServerAliveInterval 15
    ServerAliveCountMax 4
    TCPKeepAlive yes
# END NAS-EASYTIER-P2P
EOF
[[ -n "${SUDO_USER:-}" ]] && chown -R "${SUDO_USER}:${SUDO_USER}" "${ssh_dir}"
echo "[PASS] Linux EasyTier service installed"
echo "[INFO] Run: ./linux/status-linux.sh"
echo "[INFO] Then: ssh nas-et"
