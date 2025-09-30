#!/usr/bin/env bash
set -euo pipefail

echo "[*] Verifying the API responds…"
curl -fsS http://127.0.0.1:19999/api/v1/info >/dev/null && echo "[✓] Agent responding."

echo "[*] Generating CPU + Disk load for ~60s…"
if command -v stress-ng >/dev/null 2>&1; then
  sudo stress-ng --cpu 0 --io 2 --vm 1 --vm-bytes 128M --timeout 60s &
elif command -v stress >/dev/null 2>&1; then
  sudo stress --cpu "$(nproc)" --io 2 --vm 1 --vm-bytes 128M --timeout 60s &
else
  # Try to install a stress tool
  if command -v apt >/dev/null 2>&1; then
    sudo apt update && sudo apt -y install stress
    sudo stress --cpu "$(nproc)" --io 2 --vm 1 --vm-bytes 128M --timeout 60s &
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf -y install stress
    sudo stress --cpu "$(nproc)" --io 2 --vm 1 --vm-bytes 128M --timeout 60s &
  elif command -v yum >/dev/null 2>&1; then
    sudo yum -y install epel-release || true
    sudo yum -y install stress
    sudo stress --cpu "$(nproc)" --io 2 --vm 1 --vm-bytes 128M --timeout 60s &
  else
    echo "Could not find/install stress tool. Skipping synthetic load."
  fi
fi

echo "[*] Sending demo StatsD metrics to create a custom chart…"
if ! command -v nc >/dev/null 2>&1; then
  if command -v apt >/dev/null 2>&1; then sudo apt -y install netcat-openbsd; fi
  if command -v dnf >/dev/null 2>&1; then sudo dnf -y install nmap-ncat || sudo dnf -y install netcat; fi
  if command -v yum >/dev/null 2>&1; then sudo yum -y install nmap-ncat || sudo yum -y install nc; fi
fi

for i in {1..100}; do
  echo "demo.requests:1|c" | nc -w0 -u 127.0.0.1 8125
  sleep 0.1
done

echo "[*] Check charts:"
echo "    - CPU:  'System Overview' → 'CPU' (watch usage spike)"
echo "    - Disk: 'Disks' → 'Disk I/O'"
echo "    - Custom: search for 'demo.requests' under 'statsd' section"
echo
echo "[✓] Test complete. Open: http://$(hostname -I | awk '{print $1}'):19999"
