#!/bin/bash
set -e

echo "=== 1. CONVERT MUSAKARTA ICON TO THEME SVGS ==="
python3 -c "
import base64, glob
try:
    with open('/opt/musakarta-exambrowser/app_icon.png', 'rb') as f:
        b64 = base64.b64encode(f.read()).decode('ascii')
    svg = f'''<svg xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\" width=\"64\" height=\"64\" viewBox=\"0 0 64 64\">
  <image width=\"64\" height=\"64\" xlink:href=\"data:image/png;base64,{b64}\"/>
</svg>'''
    for theme_dir in glob.glob('/usr/share/lxqt/themes/*'):
        svg_path = theme_dir + '/mainmenu.svg'
        with open(svg_path, 'w') as out:
            out.write(svg)
        print('Updated', svg_path)
except Exception as e:
    print('SVG update error:', e)
"

echo "=== 2. WRITE SYSTEM MASTER PANEL.CONF ==="
cat << 'EOF' > /usr/share/lxqt/panel.conf
panels=panel1

[panel1]
plugins=mainmenu,taskbar,statusnotifier,tray,volume,worldclock,showdesktop
position=Bottom
desktop=0
panelSize=38
iconSize=26
theme=frost

[mainmenu]
type=mainmenu
filterClear=true

[taskbar]
type=taskbar
buttonWidth=180
closeOnMiddleClick=true
groupingEnabled=true

[volume]
device=0
type=volume

[worldclock]
type=worldclock
format="  hh:mm  "

[showdesktop]
alignment=Right
type=showdesktop

[statusnotifier]
alignment=Right
type=statusnotifier

[tray]
type=tray
EOF

echo "=== 3. WRITE TO USER HOMES ==="
systemctl stop gdm3 || true
killall -9 lxqt-panel 2>/dev/null || true
sleep 1

for DIR in /home/labmaster /home/tamu-lab /etc/skel; do
    mkdir -p "$DIR/.config/lxqt" "$DIR/.config/pcmanfm-qt/lxqt"
    chattr -i "$DIR/.config/lxqt/panel.conf" 2>/dev/null || true
    cp -f /usr/share/lxqt/panel.conf "$DIR/.config/lxqt/panel.conf"
    
    # Frost theme
    cat << 'EOF' > "$DIR/.config/lxqt/lxqt.conf"
[General]
__userfile__=true
icon_theme=breeze-dark
theme=frost

[Environment]
GTK_CSD=0
QT_QPA_PLATFORMTHEME=lxqt
EOF

    # Wallpaper
    cat << 'EOF' > "$DIR/.config/pcmanfm-qt/lxqt/settings.conf"
[General]
__userfile__=true

[Desktop]
Wallpaper=/usr/share/backgrounds/musakarta-bg.jpg
WallpaperMode=stretch
BgColor=#0b1b3d
FgColor=#ffffff
ShadowColor=#000000
ShowHidden=false
SortOrder=ascending
SortType=name
EOF
done

chown -R labmaster:labmaster /home/labmaster/.config 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config 2>/dev/null || true

echo "=== 4. START GDM AND SWITCH TO LIVE GUI ==="
systemctl start gdm3
sleep 5

ACTIVE_TTY=$(loginctl list-sessions --no-legend 2>/dev/null | grep -E "online|active" | grep labmaster | awk '{print $5}' | tail -n 1)
echo "Online TTY for labmaster: $ACTIVE_TTY"
if [ -n "$ACTIVE_TTY" ]; then
    chvt "${ACTIVE_TTY//tty/}" 2>/dev/null || true
fi

echo "=== TRUE SLEEK LXQT COMPLETE ==="
