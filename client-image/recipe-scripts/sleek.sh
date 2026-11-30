#!/bin/bash
set -e

echo "=== 1. STOP GDM TO SAFELY WRITE CONFIGS ==="
systemctl stop gdm3 || true
killall -9 lxqt-panel pcmanfm-qt lxqt-session openbox 2>/dev/null || true
sleep 2

echo "=== 2. DEPLOY MUSAKARTA ICONS TO SYSTEM THEMES ==="
mkdir -p /usr/share/icons/hicolor/scalable/apps /usr/share/icons/hicolor/48x48/apps /usr/share/pixmaps /usr/share/lxqt/graphics
if [ ! -f /opt/musakarta-exambrowser/app_icon.png ]; then
    curl -s http://11.11.11.188:8090/app_icon.png -o /opt/musakarta-exambrowser/app_icon.png
fi

cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/icons/hicolor/48x48/apps/musakarta.png
cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/icons/hicolor/scalable/apps/musakarta.png
cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/pixmaps/musakarta.png
cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/icons/hicolor/scalable/apps/start-here.png 2>/dev/null || true
cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/icons/hicolor/48x48/apps/lxqt.png 2>/dev/null || true
cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/icons/hicolor/scalable/apps/lxqt.png 2>/dev/null || true
cp -f /opt/musakarta-exambrowser/app_icon.png /usr/share/lxqt/graphics/lxqt-logo.png 2>/dev/null || true

# Update icon cache
gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true

echo "=== 3. WRITE MODERN PANEL CONFIG ==="
cat << 'EOF' > /tmp/target_panel.conf
[General]
__userfile__=true

[panel1]
alignment=Center
animation-duration=0
auto-hide=false
desktop=0
font-color=
font-size=10
hidpi-icons=false
icon-size=26
iconSize=26
line-count=1
lineCount=1
lock-panel=true
lockPanel=true
names=mainmenu, taskbar, statusnotifier, tray, worldclock, showdesktop
opacity=88
panel-size=38
panelSize=38
position=Bottom
reserve-space=true
theme=frost
visible-margin=true
width=100
width-percentage=true

[mainmenu]
alignment=Left
button-icon=true
button-text=
icon=/opt/musakarta-exambrowser/app_icon.png
type=mainmenu

[taskbar]
alignment=Left
auto-rotate=true
button-style=1
close-on-middle-click=true
group-by-app=true
icon-by-window-class=true
only-current-desktop=true
only-minimized=false
raise-on-current-desktop=true
show-desktop=true
type=taskbar

[statusnotifier]
alignment=Right
type=statusnotifier

[tray]
alignment=Right
type=tray

[worldclock]
alignment=Right
auto-rotate=true
format="  hh:mm  "
type=worldclock

[showdesktop]
alignment=Right
type=showdesktop
EOF

cat << 'EOF' > /tmp/target_lxqt.conf
[General]
__userfile__=true
icon_theme=breeze-dark
theme=frost

[Environment]
GTK_CSD=0
QT_QPA_PLATFORMTHEME=lxqt
EOF

cat << 'EOF' > /tmp/target_pcmanfm.conf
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

for DIR in /home/labmaster /home/tamu-lab /etc/skel; do
    mkdir -p "$DIR/.config/lxqt" "$DIR/.config/pcmanfm-qt/lxqt" "$DIR/.config/openbox"
    cp -f /tmp/target_panel.conf "$DIR/.config/lxqt/panel.conf"
    cp -f /tmp/target_lxqt.conf "$DIR/.config/lxqt/lxqt.conf"
    cp -f /tmp/target_pcmanfm.conf "$DIR/.config/pcmanfm-qt/lxqt/settings.conf"
    
    # Configure openbox sleek theme
    if [ -f /etc/xdg/openbox/rc.xml ]; then
        cp -f /etc/xdg/openbox/rc.xml "$DIR/.config/openbox/rc.xml"
    elif [ -f /etc/X11/openbox/rc.xml ]; then
        cp -f /etc/X11/openbox/rc.xml "$DIR/.config/openbox/rc.xml"
    fi
    if [ -f "$DIR/.config/openbox/rc.xml" ]; then
        sed -i 's|<name>Clearlooks</name>|<name>Onyx</name>|g' "$DIR/.config/openbox/rc.xml" || true
    fi
done

# Also copy to /etc/xdg/lxqt so default matches
mkdir -p /etc/xdg/lxqt
cp -f /tmp/target_panel.conf /etc/xdg/lxqt/panel.conf
cp -f /tmp/target_lxqt.conf /etc/xdg/lxqt/lxqt.conf

# Permissions
chown -R labmaster:labmaster /home/labmaster/.config 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config 2>/dev/null || true

echo "=== 4. START GDM AND DETECT ACTIVE DISPLAY ==="
systemctl start gdm3
sleep 6

# Find session TTY
ACTIVE_TTY=$(loginctl list-sessions --no-legend 2>/dev/null | grep labmaster | awk '{print $5}' | head -n 1)
echo "Active TTY for labmaster: $ACTIVE_TTY"
if [ -n "$ACTIVE_TTY" ]; then
    chvt "${ACTIVE_TTY//tty/}" 2>/dev/null || true
fi

echo "=== DONE MODERN LXQT SETUP ==="
