#!/bin/bash
echo "=== PRE-IMAGE AUDIT ==="
echo "--- TIMEZONE ---"
timedatectl || cat /etc/timezone
ls -l /etc/localtime

echo "--- MACHINE ID ---"
ls -l /etc/machine-id /var/lib/dbus/machine-id

echo "--- NETPLAN ---"
cat /etc/netplan/*.yaml 2>/dev/null || cat /etc/netplan/*.yml 2>/dev/null || echo "No netplan yaml"

echo "--- APT CACHE SIZE ---"
du -sh /var/cache/apt/archives 2>/dev/null || true

echo "--- USER CACHE & LOGS ---"
du -sh /home/labmaster/.cache 2>/dev/null || true
du -sh /var/log 2>/dev/null || true

echo "--- VEYON STATUS ---"
systemctl is-enabled veyon 2>/dev/null || systemctl status veyon 2>/dev/null || echo "Veyon check"

echo "--- AUDIO DEFAULT ---"
which amixer pactl 2>/dev/null || true

echo "--- FREE DISK SPACE ---"
df -h /
echo "=== AUDIT END ==="
