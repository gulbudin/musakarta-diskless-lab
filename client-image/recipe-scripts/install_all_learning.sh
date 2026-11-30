#!/bin/bash
set -e

echo "=== 1. INSTALLING LIBREOFFICE, GIMP, INKSCAPE, VLC, GEANY ==="
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    libreoffice-writer \
    libreoffice-calc \
    libreoffice-impress \
    gimp \
    inkscape \
    vlc \
    geany

echo "=== 2. INSTALLING GOOGLE CHROME NATIVE DEB ==="
curl -s http://11.11.11.188:8090/google-chrome.deb -o /tmp/google-chrome.deb
dpkg -i /tmp/google-chrome.deb || apt-get install -f -y
rm -f /tmp/google-chrome.deb

echo "=== 3. INSTALLING SCRATCH 3 (TURBOWARP DESKTOP) ==="
curl -s http://11.11.11.188:8090/turbowarp.deb -o /tmp/turbowarp.deb
dpkg -i /tmp/turbowarp.deb || apt-get install -f -y
rm -f /tmp/turbowarp.deb

echo "=== 4. DEPLOYING EDUCATIONAL SHORTCUTS TO DESKTOPS ==="
APPS=(
    "google-chrome.desktop"
    "libreoffice-writer.desktop"
    "libreoffice-calc.desktop"
    "libreoffice-impress.desktop"
    "turbowarp.desktop"
    "godot.desktop"
    "blender.desktop"
    "gimp.desktop"
    "inkscape.desktop"
    "vlc.desktop"
    "geany.desktop"
    "ExamBrowser MyCBT.desktop"
    "ExamBrowser SPMB.desktop"
)

for D in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    mkdir -p "$D"
    for APP in "${APPS[@]}"; do
        if [ -f "/usr/share/applications/$APP" ]; then
            cp -f "/usr/share/applications/$APP" "$D/"
            chmod +x "$D/$APP"
        fi
    done
done

# Pastikan nama Turbowarp lebih ramah bagi siswa "Scratch 3 (TurboWarp)"
for D in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    if [ -f "$D/turbowarp.desktop" ]; then
        sed -i 's/^Name=.*/Name=Scratch 3 (Coding)/g' "$D/turbowarp.desktop" || true
    fi
done

chown -R labmaster:labmaster /home/labmaster/Desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/Desktop 2>/dev/null || true

echo "=== 5. REFRESHING DESKTOP ==="
su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure" 2>/dev/null || true

echo "=== COMPLETE EDUCATIONAL SUITE INSTALLED SUCCESSFULLY ==="
