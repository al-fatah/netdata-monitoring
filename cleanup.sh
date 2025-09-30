#!/usr/bin/env bash
set -euo pipefail

echo "[*] Stopping Netdata…"
sudo systemctl stop netdata || true
sudo systemctl disable netdata || true

echo "[*] Removing Netdata package…"
if command -v apt >/dev/null 2>&1; then
  sudo apt -y purge netdata || true
  sudo apt -y autoremove || true
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf -y remove netdata || true
elif command -v yum >/dev/null 2>&1; then
  sudo yum -y remove netdata || true
fi

echo "[*] Deleting residual data/config/logs…"
sudo rm -rf /etc/netdata /var/lib/netdata /var/cache/netdata /var/log/netdata /usr/lib/netdata 2>/dev/null || true

echo "[*] Closing firewall port (best-effort)…"
sudo ufw delete allow 19999/tcp 2>/dev/null || true
sudo firewall-cmd --remove-port=19999/tcp --permanent 2>/dev/null || true
sudo firewall-cmd --reload 2>/dev/null || true

echo "[✓] Cleanup complete."
