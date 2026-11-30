#!/bin/bash
set -e

echo "=== Customizing LXQt to Modern Sleek Look ==="

# 1. Pastikan icon Musakarta ada di /opt/musakarta-exambrowser/app_icon.png
mkdir -p /opt/musakarta-exambrowser
if [ ! -f /opt/musakarta-exambrowser/app_icon.png ]; then
    curl -s http://11.11.11.188:8090/app_icon.png -o /opt/musakarta-exambrowser/app_icon.png
fi

# 2. Fungsi untuk customize panel.conf
customize_panel() {
    local PCONF="$1"
    mkdir -p "$(dirname "$PCONF")"
    
    cat << 'EOF' > "$PCONF"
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
line-count=1
lock-panel=true
names=mainmenu, taskbar, statusnotifier, tray, worldclock, showdesktop
opacity=90
panel-size=38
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
}

# 3. Fungsi untuk lxqt.conf (theme: frost)
customize_lxqt_conf() {
    local LCONF="$1"
    mkdir -p "$(dirname "$LCONF")"
    cat << 'EOF' > "$LCONF"
[General]
__userfile__=true
icon_theme=breeze-dark
theme=frost

[Environment]
GTK_CSD=0
QT_QPA_PLATFORMTHEME=lxqt
EOF
}

# 4. Openbox rc.xml theme (Onyx or Clearlooks - sleek dark)
customize_openbox() {
    local OCONF="$1"
    mkdir -p "$(dirname "$OCONF")"
    if [ ! -f "$OCONF" ]; then
        if [ -f /etc/xdg/openbox/rc.xml ]; then
            cp /etc/xdg/openbox/rc.xml "$OCONF"
        elif [ -f /etc/X11/openbox/rc.xml ]; then
            cp /etc/X11/openbox/rc.xml "$OCONF"
        fi
    fi
    if [ -f "$OCONF" ]; then
        sed -i 's|<name>.*</name><!-- theme -->|<name>Onyx</name>|g' "$OCONF" || true
        sed -i 's|<name>Clearlooks</name>|<name>Onyx</name>|g' "$OCONF" || true
    fi
}

# 5. Apply ke labmaster, tamu-lab, dan skel
for UHOME in /home/labmaster /home/tamu-lab /etc/skel; do
    echo "Configuring for $UHOME..."
    customize_panel "$UHOME/.config/lxqt/panel.conf"
    customize_lxqt_conf "$UHOME/.config/lxqt/lxqt.conf"
    customize_openbox "$UHOME/.config/openbox/rc.xml"
    
    # Wallpaper pcmanfm-qt
    mkdir -p "$UHOME/.config/pcmanfm-qt/lxqt"
    cat << 'EOF' > "$UHOME/.config/pcmanfm-qt/lxqt/settings.conf"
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

echo "=== LXQt Customization Applied Successfully ==="
