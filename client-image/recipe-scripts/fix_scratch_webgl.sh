#!/bin/bash
killall -9 turbowarp-desktop 2>/dev/null || true
sleep 1

# Check config files
echo "=== Config files ==="
find /home/labmaster/.config/ -name "*turbo*" 2>/dev/null
find /home/labmaster/.config/turbowarp-desktop/ -maxdepth 2 2>/dev/null

# Update desktop launcher with software WebGL flags
cat << 'DESK' > /usr/share/applications/turbowarp-desktop.desktop
[Desktop Entry]
Name=TurboWarp
GenericName=Scratch 3 Desktop
Comment=Offline editor for Scratch 3 with fast compiler
Exec=turbowarp-desktop --ignore-gpu-blocklist --enable-webgl %U
Terminal=false
Type=Application
Icon=turbowarp
Categories=Development;Education;
MimeType=application/x.scratch.sb3;
StartupWMClass=TurboWarp
DESK

cat << 'DESK2' > /home/labmaster/Desktop/scratch3.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Scratch 3 (Coding)
Comment=Aplikasi Coding Visual & Animasi Siswa
Exec=turbowarp-desktop --ignore-gpu-blocklist --enable-webgl %U
Icon=turbowarp
Terminal=false
Categories=Education;Development;
StartupNotify=true
DESK2
chmod 755 /home/labmaster/Desktop/scratch3.desktop
chown labmaster:labmaster /home/labmaster/Desktop/scratch3.desktop
cp -f /home/labmaster/Desktop/scratch3.desktop /etc/skel/Desktop/scratch3.desktop 2>/dev/null || true

# Test running as labmaster
su - labmaster -c "DISPLAY=:0 nohup turbowarp-desktop --ignore-gpu-blocklist --enable-webgl >/tmp/tw.log 2>&1 &"
sleep 4
echo "=== TW Log ==="
cat /tmp/tw.log | tail -n 20
