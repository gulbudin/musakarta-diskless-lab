#!/bin/bash
set -e

echo "=== 1. DOWNLOADING AUDIO ICON ==="
curl -s http://11.11.11.188:8090/audio-test.svg -o /usr/share/pixmaps/audio-test.svg

# Convert to PNG using inkscape
inkscape /usr/share/pixmaps/audio-test.svg -o /usr/share/pixmaps/audio-test.png -w 128 -h 128 2>/dev/null || cp /usr/share/pixmaps/audio-test.svg /usr/share/pixmaps/audio-test.png

echo "=== 2. UPDATING DESKTOP ENTRY WITH EXPLICIT ICON ==="
cat << 'EOF' > /usr/share/applications/test-audio-lab.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Uji Audio & Multimedia
Comment=Uji suara speaker/headset dan auto-instal driver audio
Exec=/usr/local/bin/test-audio-lab.sh
Icon=/usr/share/pixmaps/audio-test.png
Terminal=false
Categories=AudioVideo;Audio;
EOF

chmod +x /usr/share/applications/test-audio-lab.desktop

echo "=== 3. PROPAGATING TO DESKTOPS ==="
for D in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    mkdir -p "$D"
    cp -f /usr/share/applications/test-audio-lab.desktop "$D/"
    chmod +x "$D/test-audio-lab.desktop"
done

chown -R labmaster:labmaster /home/labmaster/Desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/Desktop 2>/dev/null || true

echo "=== 4. REFRESHING DESKTOP ICONS ==="
su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure" 2>/dev/null || true

echo "=== AUDIO ICON UPDATE COMPLETED ==="
