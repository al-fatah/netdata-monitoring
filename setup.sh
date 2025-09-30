#!/usr/bin/env bash
set -euo pipefail

echo "[*] Installing Netdata (stable)…"
if command -v apt >/dev/null 2>&1 || command -v dnf >/dev/null 2>&1 || command -v yum >/dev/null 2>&1; then
  bash <(curl -Ss https://my-netdata.io/kickstart.sh) --stable-channel --disable-telemetry
else
  echo "Unsupported distro. Please use a Debian/Ubuntu or RHEL/Fedora/CentOS/Rocky/Amazon Linux family."
  exit 1
fi

echo "[*] Enabling LAN access on port 19999…"
sudo mkdir -p /etc/netdata
if grep -q 'bind to' /etc/netdata/netdata.conf 2>/dev/null; then
  sudo sed -i -E 's/^#? *bind to *=.*/ bind to = 0.0.0.0/' /etc/netdata/netdata.conf
else
  echo -e "[web]\n\tbind to = 0.0.0.0" | sudo tee -a /etc/netdata/netdata.conf >/dev/null
fi

echo "[*] Enabling StatsD input…"
if grep -q '^\[statsd\]' /etc/netdata/netdata.conf 2>/dev/null; then
  sudo sed -i -E 's/^#? *enabled *=.*/    enabled = yes/' /etc/netdata/netdata.conf
else
  cat <<'CFG' | sudo tee -a /etc/netdata/netdata.conf >/dev/null
[statsd]
    enabled = yes
CFG
fi

echo "[*] Creating CPU alert (warn>80%, crit>95%)…"
sudo mkdir -p /etc/netdata/health.d
sudo tee /etc/netdata/health.d/cpu_usage.conf >/dev/null <<'EOF'
alarm: cpu_usage_high
on: system.cpu
lookup: average -1m percentage of user,system,softirq,irq,nice
every: 10s
warn:  $this > 80
crit:  $this > 95
info: Average CPU utilization (non-idle) over the last minute.
EOF

echo "[*] Opening firewall if present…"
sudo ufw allow 19999/tcp 2>/dev/null || true
sudo firewall-cmd --add-port=19999/tcp --permanent 2>/dev/null || true
sudo firewall-cmd --reload 2>/dev/null || true

echo "[*] Restarting Netdata…"
sudo systemctl restart netdata

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
IP="${IP:-127.0.0.1}"
echo
echo "[✓] Netdata is up. Open:  http://${IP}:19999"
echo "    (Tip: search for 'CPU', 'Disk', 'Memory' charts)"
