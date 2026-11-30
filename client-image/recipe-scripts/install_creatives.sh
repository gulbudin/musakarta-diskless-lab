#!/bin/bash
set -e

echo "=== PREVENTING PAPIRUS LOCK ==="
dpkg -P --force-all papirus-icon-theme 2>/dev/null || true
apt-mark hold papirus-icon-theme 2>/dev/null || true
dpkg --configure -a --force-all || true

echo "=== 1. INSTALLING BLENDER VIA APT ==="
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y blender unzip

echo "=== 2. INSTALLING GODOT ENGINE 4.3 ==="
mkdir -p /opt/godot /usr/share/applications /usr/share/icons/hicolor/scalable/apps /usr/share/pixmaps

curl -s http://11.11.11.188:8090/godot.zip -o /tmp/godot.zip
unzip -q -o /tmp/godot.zip -d /opt/godot/
mv -f /opt/godot/Godot_v4.3-stable_linux* /opt/godot/godot
chmod 755 /opt/godot/godot
rm -f /tmp/godot.zip
ln -sf /opt/godot/godot /usr/local/bin/godot

curl -s http://11.11.11.188:8090/godot.svg -o /usr/share/icons/hicolor/scalable/apps/godot.svg
cp -f /usr/share/icons/hicolor/scalable/apps/godot.svg /usr/share/pixmaps/godot.svg

cat << 'EOF' > /usr/share/applications/godot.desktop
[Desktop Entry]
Name=Godot Engine
GenericName=Game Engine
Comment=Multi-platform 2D and 3D game engine
Exec=/opt/godot/godot
Icon=godot
Terminal=false
Type=Application
Categories=Development;IDE;
MimeType=application/x-godot-project;
EOF

gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true

echo "=== 3. DEPLOYING SHORTCUTS TO DESKTOPS ==="
for D in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    mkdir -p "$D"
    if [ -f /usr/share/applications/blender.desktop ]; then
        cp -f /usr/share/applications/blender.desktop "$D/"
        chmod +x "$D/blender.desktop"
    fi
    if [ -f /usr/share/applications/godot.desktop ]; then
        cp -f /usr/share/applications/godot.desktop "$D/"
        chmod +x "$D/godot.desktop"
    fi
done

chown -R labmaster:labmaster /home/labmaster/Desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/Desktop 2>/dev/null || true

echo "=== 4. REFRESHING DESKTOP ==="
su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure" 2>/dev/null || true

echo "=== BLENDER AND GODOT INSTALLATION COMPLETE ==="
