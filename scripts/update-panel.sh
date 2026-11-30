#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - QUICK PANEL & CONFIG UPDATE SCRIPT
#  SMP Muhammadiyah 1 Jakarta
# ==============================================================================

set -e

if [ "$EUID" -ne 0 ]; then
  echo "[ERROR] Skrip ini harus dijalankan sebagai root (sudo bash update-panel.sh)"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=== 1. Menarik Update Terbaru dari GitHub ==="
cd "$SCRIPT_DIR"
git pull origin main || git pull origin master

echo "=== 2. Menyalin Update ke /opt/lab-panel ==="
cp -r "$SCRIPT_DIR/web-panel/app" /opt/lab-panel/app/
cp -r "$SCRIPT_DIR/web-panel/resources" /opt/lab-panel/app/
cp -r "$SCRIPT_DIR/web-panel/routes" /opt/lab-panel/app/
cp -r "$SCRIPT_DIR/web-panel/config" /opt/lab-panel/app/

echo "=== 3. Menyalin Konfigurasi Agen & Lock Screen Terbaru ==="
cp -f "$SCRIPT_DIR/configs/ltsp/client-setup.sh" /etc/ltsp/client-setup.sh
cp -f "$SCRIPT_DIR/configs/ltsp/lab-agent.py" /etc/ltsp/lab-agent.py
cp -f "$SCRIPT_DIR/configs/ltsp/musakarta-lockscreen.py" /etc/ltsp/musakarta-lockscreen.py
chmod +x /etc/ltsp/*.sh /etc/ltsp/*.py

echo "=== 4. Memperbarui ltsp.img Ramdisk ==="
ltsp initrd

echo "=== 5. Membersihkan Cache Laravel & Optimasi ==="
cd /opt/lab-panel/app
php artisan view:clear
php artisan config:clear
php artisan optimize:clear
chown -R www-data:www-data /opt/lab-panel

echo "=== 6. Merestart Service Nginx & PHP ==="
systemctl restart php8.3-fpm
systemctl reload nginx

echo "=== UPDATE SELESAI DENGAN SUKSES! 🚀 ==="
