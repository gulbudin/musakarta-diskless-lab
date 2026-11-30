#!/bin/bash
set -x

echo "=== 1. TIMEZONE CHECK & SETUP ==="
timedatectl set-timezone Asia/Jakarta 2>/dev/null || true
ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
echo "Asia/Jakarta" > /etc/timezone
date
timedatectl || true

echo "=== 2. DESKTOP EXECUTABLE TRUST ENFORCEMENT ==="
# Ensure pcmanfm-qt config has TrustExecutables and no prompt
mkdir -p /home/labmaster/.config/pcmanfm-qt/lxqt
cat << 'CONF' > /home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf
[General]
su_cmd=pkexec %s

[Behavior]
TrustExecutables=true
LaunchExecutableWithoutPrompt=true
SingleClick=false

[Desktop]
Wallpaper=/usr/share/backgrounds/musakarta-lab-blue.png
WallpaperMode=stretch
BgColor=#0b192c
FgColor=#ffffff
ShadowColor=#000000
ShowHidden=false
SortBy=0
SortOrder=0
IconSize=48
CONF

cp -f /home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf /etc/skel/.config/pcmanfm-qt/lxqt/settings.conf 2>/dev/null || true
chown -R labmaster:labmaster /home/labmaster/.config

# Set gio trust on all desktop icons
for f in /home/labmaster/Desktop/*.desktop; do
    [ -f "$f" ] || continue
    chmod 755 "$f"
    chown labmaster:labmaster "$f"
    su - labmaster -c "gio set -t string '$f' metadata::trusted true 2>/dev/null || true"
    su - labmaster -c "gio set -t string '$f' metadata::trusted yes 2>/dev/null || true"
done

# Restart PCManFM-Qt desktop safely so it loads new settings
killall pcmanfm-qt 2>/dev/null || true
sleep 1
su - labmaster -c "DISPLAY=:0 nohup pcmanfm-qt --desktop >/dev/null 2>&1 &"

echo "=== 3. PRE-IMAGE CHECKLIST RESULTS ==="
echo "Date & Time: $(date)"
echo "Timezone link: $(readlink -f /etc/localtime)"
echo "Free Disk: $(df -h / | awk 'NR==2 {print $4}')"
echo "Apt cache: $(du -sh /var/cache/apt/archives | awk '{print $1}')"

echo "=== DONE ==="
