#!/bin/bash
set -e

echo "=== 1. RESTORING DEFAULT START MENU ICON ==="
cd /tmp
apt-get download lxqt-themes
mkdir -p /tmp/lxqt_orig
dpkg-deb -x lxqt-themes*.deb /tmp/lxqt_orig/
cp -rf /tmp/lxqt_orig/usr/share/lxqt/themes/* /usr/share/lxqt/themes/
rm -rf /tmp/lxqt_orig /tmp/lxqt-themes*.deb
echo "Original LXQt theme icons restored."

echo "=== 2. DISABLING UNUSED SYSTEM SERVICES ==="
# ModemManager
systemctl stop ModemManager.service 2>/dev/null || true
systemctl disable ModemManager.service 2>/dev/null || true
systemctl mask ModemManager.service 2>/dev/null || true

# Multipathd (SAN storage controller)
systemctl stop multipathd.service 2>/dev/null || true
systemctl disable multipathd.service 2>/dev/null || true
systemctl mask multipathd.service 2>/dev/null || true

# Fwupd (Firmware updates)
systemctl stop fwupd.service 2>/dev/null || true
systemctl disable fwupd.service 2>/dev/null || true
systemctl mask fwupd.service 2>/dev/null || true

# Crash & error reporting
systemctl stop apport.service whoopsie.service kerneloops.service 2>/dev/null || true
systemctl disable apport.service whoopsie.service kerneloops.service 2>/dev/null || true
systemctl mask apport.service whoopsie.service kerneloops.service 2>/dev/null || true

# CUPS network browsing
systemctl stop cups-browsed.service 2>/dev/null || true
systemctl disable cups-browsed.service 2>/dev/null || true

# Bluetooth
systemctl stop bluetooth.service 2>/dev/null || true
systemctl disable bluetooth.service 2>/dev/null || true

echo "=== 3. DISABLING EVOLUTION DATA SERVER & UPDATE NOTIFIER ==="
# Mask user services for evolution-data-server globally
systemctl --global mask \
    evolution-source-registry.service \
    evolution-addressbook-factory.service \
    evolution-calendar-factory.service \
    evolution-data-server.service 2>/dev/null || true

# Kill running evolution processes
killall -9 evolution-alarm-notify evolution-source-registry evolution-addressbook-factory evolution-calendar-factory update-notifier 2>/dev/null || true

# Disable autostart
mkdir -p /etc/xdg/autostart
for AUTO in org.gnome.Evolution-alarm-notify.desktop update-notifier.desktop; do
    if [ -f "/etc/xdg/autostart/$AUTO" ]; then
        sed -i '/Hidden=true/d' "/etc/xdg/autostart/$AUTO"
        echo "Hidden=true" >> "/etc/xdg/autostart/$AUTO"
    fi
done

echo "=== 4. RESTARTING GDM3 / LXQT SESSION CLEANLY ==="
# Restart gdm3 to reload entire graphical environment cleanly
systemctl restart gdm3

echo "=== OPTIMIZATION AND DEFAULT ICON RESTORE COMPLETED ==="
