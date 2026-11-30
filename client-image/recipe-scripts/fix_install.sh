#!/bin/bash
set -e

echo "=== 1. KILLING STUCK DPKG & CLEARING LOCKS ==="
killall -9 dpkg apt-get 2>/dev/null || true
rm -f /var/lib/dpkg/lock* /var/cache/apt/archives/lock /var/lib/apt/lists/lock 2>/dev/null || true
sleep 1

echo "=== 2. PURGING PAPIRUS FROM DPKG STATUS ==="
python3 -c "
with open('/var/lib/dpkg/status', 'r') as f:
    text = f.read()
blocks = text.split('\n\n')
clean_blocks = [b for b in blocks if not b.startswith('Package: papirus-icon-theme')]
with open('/var/lib/dpkg/status', 'w') as f:
    f.write('\n\n'.join(clean_blocks))
print('Removed papirus, kept', len(clean_blocks), 'packages')
"
rm -f /var/cache/apt/archives/papirus*.deb 2>/dev/null || true
dpkg --configure -a || true

echo "=== 3. INSTALLING BLENDER ==="
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y blender unzip

echo "=== 4. INSTALLING GODOT 4.3 ==="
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

echo "=== 5. DEPLOYING DESKTOP SHORTCUTS ==="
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

echo "=== 6. REFRESHING DESKTOP & SWITCHING TO GUI ==="
chvt 5 2>/dev/null || true

echo "=== ALL FINISHED SUCCESSFULLY ==="
