#!/bin/bash
set -e

echo "=========================================================="
echo "  FINAL MASTER IMAGE PREPARATION & DIET CLEANUP"
echo "  SMP Muhammadiyah 1 Jakarta (Musakarta Lab)"
echo "=========================================================="

# 1. GOOGLE CHROME HOMEPAGE & BOOKMARKS POLICY
echo "[1/6] Configuring Chrome Homepage & Managed Bookmarks..."
mkdir -p /etc/opt/chrome/policies/managed /etc/chromium/policies/managed
cat << 'POL' > /etc/opt/chrome/policies/managed/cbt_bookmarks.json
{
  "HomepageLocation": "https://cbt.smpmusakarta.sch.id",
  "HomepageIsNewTabPage": false,
  "RestoreOnStartup": 4,
  "RestoreOnStartupURLs": [
    "https://cbt.smpmusakarta.sch.id"
  ],
  "BookmarkBarEnabled": true,
  "ManagedBookmarks": [
    {
      "name": "Portal CBT Musakarta",
      "url": "https://cbt.smpmusakarta.sch.id"
    },
    {
      "name": "Website SMP Muhammadiyah 1",
      "url": "https://smpmusakarta.sch.id"
    },
    {
      "name": "SPMB Online",
      "url": "https://spmb.smpmusakarta.sch.id"
    }
  ]
}
POL
cp -f /etc/opt/chrome/policies/managed/cbt_bookmarks.json /etc/chromium/policies/managed/cbt_bookmarks.json

# 2. AUTOLOGIN & USER SKEL SYNCHRONIZATION
echo "[2/6] Synchronizing tamu-lab & labmaster Desktop & Autologin..."
# Ensure tamu-lab user exists
id tamu-lab 2>/dev/null || useradd -m -s /bin/bash tamu-lab

# Setup desktop and pcmanfm-qt for both users and skel
for UDIR in /home/labmaster /home/tamu-lab /etc/skel; do
    mkdir -p "$UDIR/Desktop" "$UDIR/.config/pcmanfm-qt/default" "$UDIR/.config/pcmanfm-qt/lxqt"
    
    # Copy desktop shortcuts
    cp -f /home/labmaster/Desktop/*.desktop "$UDIR/Desktop/" 2>/dev/null || true
    chmod 755 "$UDIR/Desktop"/*.desktop 2>/dev/null || true
    
    # Copy settings.conf
    cp -f /home/labmaster/.config/pcmanfm-qt/default/settings.conf "$UDIR/.config/pcmanfm-qt/default/settings.conf" 2>/dev/null || true
    cp -f /home/labmaster/.config/pcmanfm-qt/default/settings.conf "$UDIR/.config/pcmanfm-qt/lxqt/settings.conf" 2>/dev/null || true
done

# Fix ownership
chown -R labmaster:labmaster /home/labmaster 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab 2>/dev/null || true

# Configure SDDM / LightDM autologin for tamu-lab (diskless default)
if [ -d /etc/sddm.conf.d ] || which sddm 2>/dev/null; then
    mkdir -p /etc/sddm.conf.d
    cat << 'SDDM' > /etc/sddm.conf.d/autologin.conf
[Autologin]
User=tamu-lab
Session=lxqt
Relogin=false
SDDM
fi

if [ -f /etc/lightdm/lightdm.conf ] || which lightdm 2>/dev/null; then
    mkdir -p /etc/lightdm/lightdm.conf.d
    cat << 'LDM' > /etc/lightdm/lightdm.conf.d/autologin.conf
[Seat:*]
autologin-user=tamu-lab
autologin-user-timeout=0
user-session=lxqt
LDM
fi

# 3. UNIVERSAL NETPLAN (DHCP FOR ALL ETHERNET INTERFACES)
echo "[3/6] Setting up Universal Netplan without hardcoded MAC..."
rm -f /etc/netplan/*.yaml /etc/netplan/*.yml
cat << 'NET' > /etc/netplan/01-universal-dhcp.yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    all-en:
      match:
        name: "en*"
      dhcp4: true
      dhcp4-overrides:
        use-dns: true
    all-eth:
      match:
        name: "eth*"
      dhcp4: true
      dhcp4-overrides:
        use-dns: true
NET
chmod 600 /etc/netplan/01-universal-dhcp.yaml

# 4. RESET MACHINE-ID (UNIQUE IDENTITY FOR DISKLESS CLIENTS)
echo "[4/6] Resetting machine-id..."
> /etc/machine-id
rm -f /var/lib/dbus/machine-id
ln -sf /etc/machine-id /var/lib/dbus/machine-id

# 5. DIET IMAGE CLEANUP (SHRINK IMAGE SIZE)
echo "[5/6] Performing Diet Image cleanup..."
# Clean APT cache
apt-get autoremove -y 2>/dev/null || true
apt-get clean
rm -rf /var/cache/apt/archives/*.deb /var/cache/apt/archives/partial/*

# Vacuum systemd logs
journalctl --vacuum-time=1d 2>/dev/null || true
rm -rf /var/log/*.gz /var/log/*.[0-9] /var/log/journal/*/*

# Clean temp directories & user caches
rm -rf /tmp/* /var/tmp/* /var/crash/*
rm -rf /home/labmaster/.cache/* /home/tamu-lab/.cache/* /root/.cache/*

# Clear bash history
> /root/.bash_history
> /home/labmaster/.bash_history 2>/dev/null || true
> /home/tamu-lab/.bash_history 2>/dev/null || true

# 6. TIMEZONE & VEYON CONFIRMATION
echo "[6/6] Verifying Timezone & Veyon..."
timedatectl set-timezone Asia/Jakarta 2>/dev/null || true
ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
echo "Asia/Jakarta" > /etc/timezone

systemctl enable veyon 2>/dev/null || true

echo "=========================================================="
echo "  PREPARATION COMPLETE! SYSTEM IS CLEAN & DIET-READY."
echo "  Free Disk Space: $(df -h / | awk 'NR==2 {print $4}')"
echo "  Date & Time: $(date)"
echo "=========================================================="
