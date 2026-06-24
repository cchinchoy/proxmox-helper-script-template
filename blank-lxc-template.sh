#!/usr/bin/env bash
set -euo pipefail

# Blank Proxmox LXC app template.
# Run this script on the Proxmox host as root.
#
# Usage:
#   bash blank-lxc-template.sh
#
# Optional overrides:
#   CTID=230 HOSTNAME=yt-downloader IP_CONFIG=dhcp bash blank-lxc-template.sh

APP_NAME="${APP_NAME:-Blank App}"
APP_SLUG="${APP_SLUG:-blank-app}"
CTID="${CTID:-230}"
HOSTNAME="${HOSTNAME:-$APP_SLUG}"
TEMPLATE_STORAGE="${TEMPLATE_STORAGE:-local}"
ROOTFS_STORAGE="${ROOTFS_STORAGE:-local-lvm}"
TEMPLATE="${TEMPLATE:-debian-12-standard_12.7-1_amd64.tar.zst}"
DISK_SIZE="${DISK_SIZE:-8}"
MEMORY="${MEMORY:-1024}"
SWAP="${SWAP:-512}"
CORES="${CORES:-2}"
BRIDGE="${BRIDGE:-vmbr0}"
IP_CONFIG="${IP_CONFIG:-dhcp}"
GATEWAY="${GATEWAY:-}"
START_ON_BOOT="${START_ON_BOOT:-1}"
UNPRIVILEGED="${UNPRIVILEGED:-1}"
DOWNLOADS_MOUNT="${DOWNLOADS_MOUNT:-}"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
BOOTSTRAP_SCRIPT="$SCRIPT_DIR/install-inside-lxc.sh"
TEMPLATE_PATH="/var/lib/vz/template/cache/$TEMPLATE"

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Run this script as root on the Proxmox host."
    exit 1
  fi
}

require_proxmox() {
  if ! command -v pct >/dev/null 2>&1; then
    echo "pct was not found. Run this on a Proxmox VE host."
    exit 1
  fi
}

download_template_if_needed() {
  if [[ -f "$TEMPLATE_PATH" ]]; then
    return
  fi

  echo "Template not found: $TEMPLATE"
  echo "Downloading Debian 12 template to storage '$TEMPLATE_STORAGE'..."
  pveam update
  pveam download "$TEMPLATE_STORAGE" "$TEMPLATE"
}

create_lxc() {
  if pct status "$CTID" >/dev/null 2>&1; then
    echo "Container $CTID already exists. Refusing to overwrite it."
    exit 1
  fi

  local net_config="name=eth0,bridge=$BRIDGE,ip=$IP_CONFIG"
  if [[ -n "$GATEWAY" && "$IP_CONFIG" != "dhcp" ]]; then
    net_config="$net_config,gw=$GATEWAY"
  fi

  echo "Creating LXC $CTID ($HOSTNAME)..."
  pct create "$CTID" "$TEMPLATE_PATH" \
    --hostname "$HOSTNAME" \
    --cores "$CORES" \
    --memory "$MEMORY" \
    --swap "$SWAP" \
    --rootfs "$ROOTFS_STORAGE:$DISK_SIZE" \
    --net0 "$net_config" \
    --ostype debian \
    --unprivileged "$UNPRIVILEGED" \
    --features nesting=1 \
    --onboot "$START_ON_BOOT" \
    --start 1
}

add_downloads_mount_if_set() {
  if [[ -z "$DOWNLOADS_MOUNT" ]]; then
    return
  fi

  if [[ ! -d "$DOWNLOADS_MOUNT" ]]; then
    echo "Downloads mount path does not exist on host: $DOWNLOADS_MOUNT"
    exit 1
  fi

  echo "Adding host downloads mount: $DOWNLOADS_MOUNT -> /srv/downloads"
  pct set "$CTID" -mp0 "$DOWNLOADS_MOUNT,mp=/srv/downloads"
}

run_bootstrap() {
  if [[ ! -f "$BOOTSTRAP_SCRIPT" ]]; then
    echo "Missing bootstrap script: $BOOTSTRAP_SCRIPT"
    exit 1
  fi

  echo "Copying bootstrap script into LXC..."
  pct push "$CTID" "$BOOTSTRAP_SCRIPT" /root/install-inside-lxc.sh -perms 0755

  echo "Running bootstrap inside LXC..."
  pct exec "$CTID" -- bash /root/install-inside-lxc.sh
}

print_summary() {
  local ip
  ip="$(pct exec "$CTID" -- hostname -I 2>/dev/null | awk '{print $1}' || true)"

  echo
  echo "$APP_NAME LXC created."
  echo "Container ID: $CTID"
  echo "Hostname:     $HOSTNAME"
  if [[ -n "$ip" ]]; then
    echo "IP address:   $ip"
    echo "SSH/SFTP:     ssh media@$ip"
  fi
  echo
  echo "Next steps:"
  echo "  1. Edit install-inside-lxc.sh for your app install steps."
  echo "  2. Re-run this script with a new CTID, or run the edited bootstrap manually."
}

main() {
  require_root
  require_proxmox
  download_template_if_needed
  create_lxc
  add_downloads_mount_if_set
  run_bootstrap
  print_summary
}

main "$@"
