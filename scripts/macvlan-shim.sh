#!/usr/bin/env bash
# Creates a macvlan "shim" so OMV can reach Pi-hole (192.168.1.5), which runs on macvlan.
# Run on OMV as root.
#   sudo ./macvlan-shim.sh install   # create the shim now and on every boot
#   sudo ./macvlan-shim.sh remove    # remove the shim and the boot service
set -euo pipefail

SHIM_NAME="macvlan-shim"
SHIM_IP="192.168.1.40"
CONTAINER_IPS=("192.168.1.5")
SERVICE_FILE="/etc/systemd/system/macvlan-shim.service"
SCRIPT_PATH="$(readlink -f "$0")"

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo $0 $1" >&2
  exit 1
fi

up() {
  local parent
  parent=$(ip route show default | awk '{print $5; exit}')
  if [[ -z "$parent" ]]; then
    echo "No default route found, cannot pick the LAN interface." >&2
    exit 1
  fi

  if ! ip link show "$SHIM_NAME" &>/dev/null; then
    ip link add "$SHIM_NAME" link "$parent" type macvlan mode bridge
  fi
  if ! ip addr show dev "$SHIM_NAME" | grep -q "$SHIM_IP/"; then
    ip addr add "$SHIM_IP/32" dev "$SHIM_NAME"
  fi
  ip link set "$SHIM_NAME" up
  for ip in "${CONTAINER_IPS[@]}"; do
    ip route replace "$ip/32" dev "$SHIM_NAME"
  done
  echo "Shim up: $SHIM_NAME on $parent, address $SHIM_IP"
}

down() {
  for ip in "${CONTAINER_IPS[@]}"; do
    ip route del "$ip/32" dev "$SHIM_NAME" 2>/dev/null || true
  done
  ip link del "$SHIM_NAME" 2>/dev/null || true
  echo "Shim down"
}

install() {
  up
  cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=Macvlan shim so OMV can reach Pi-hole
After=network-online.target docker.service
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=$SCRIPT_PATH up
ExecStop=$SCRIPT_PATH down

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload
  systemctl enable --now macvlan-shim.service
  echo "Installed. The shim will come back after every reboot."
}

remove() {
  systemctl disable --now macvlan-shim.service 2>/dev/null || true
  rm -f "$SERVICE_FILE"
  systemctl daemon-reload
  down
  echo "Removed."
}

case "${1:-}" in
  install) install ;;
  remove) remove ;;
  up) up ;;
  down) down ;;
  *) echo "Usage: sudo $0 {install|remove}" >&2; exit 1 ;;
esac
