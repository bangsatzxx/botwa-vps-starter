#!/usr/bin/env bash
# Installer sekali jalan buat VPS Ubuntu/Debian: Node.js LTS, PM2,
# ffmpeg (buat stiker/media), git, dan swap 2 GB kalau RAM kecil.
set -euo pipefail

echo "==> Update paket dasar"
sudo apt-get update -y
sudo apt-get install -y curl git build-essential ffmpeg ca-certificates gnupg

if ! command -v node >/dev/null 2>&1; then
  echo "==> Pasang Node.js LTS (NodeSource)"
  curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
  sudo apt-get install -y nodejs
fi
echo "Node: $(node -v)  npm: $(npm -v)"

if ! command -v pm2 >/dev/null 2>&1; then
  echo "==> Pasang PM2"
  sudo npm install -g pm2
  pm2 install pm2-logrotate || true
fi

# Swap 2 GB kalau RAM di bawah 3 GB dan belum ada swap sama sekali.
RAM_MB=$(free -m | awk '/^Mem:/ {print $2}')
SWAP_MB=$(free -m | awk '/^Swap:/ {print $2}')
if [ "$RAM_MB" -lt 3072 ] && [ "$SWAP_MB" -eq 0 ]; then
  echo "==> RAM ${RAM_MB} MB, bikin swap 2 GB"
  sudo fallocate -l 2G /swapfile || sudo dd if=/dev/zero of=/swapfile bs=1M count=2048
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

echo "==> Beres. Lanjut: npm install && pm2 start ecosystem.config.cjs"
