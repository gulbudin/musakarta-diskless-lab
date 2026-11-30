#!/bin/bash
set -x

for CONF_DIR in /home/labmaster/.config/lxqt /home/tamu-lab/.config/lxqt /etc/skel/.config/lxqt; do
    mkdir -p "$CONF_DIR"
    cat << 'EOF' > "$CONF_DIR/lxqt.conf"
[General]
theme=frost
icon_theme=breeze-dark

[Environment]
BROWSER=google-chrome
EOF

    cat << 'EOF' > "$CONF_DIR/session.conf"
[General]
theme=frost
window_manager=openbox

[Keyboard]
numlock=true
EOF

    cat << 'EOF' > "$CONF_DIR/panel.conf"
[General]
panels=main

[main]
alignment=Left
animation-duration=150
autohide=false
background-color=@Invalid()
desktop=0
font-color=@Invalid()
hidpi-icons=false
icon-size=28
line-count=1
lock-panel=true
names=mainmenu,taskbar,statusnotifier,tray,clock,showdesktop
opacity=100
panelSize=40
position=Bottom
reserve-space=true
screen=0
width=100
width-percentage=true

[mainmenu]
alignment=Left
button-icon=/opt/musakarta-exambrowser/app_icon.png
button-text=
button-text-visible=false
show-recent=false
type=mainmenu

[taskbar]
alignment=Left
button-style=IconAndText
close-on-middle-click=true
font-color=@Invalid()
grouping=true
raise-on-desktop-switch=true
show-desktop=current
show-only-minimized=false
type=taskbar

[statusnotifier]
alignment=Right
type=statusnotifier

[tray]
alignment=Right
type=tray

[clock]
alignment=Right
format="hh:mm AP"
type=clock

[showdesktop]
alignment=Right
type=showdesktop
EOF
done

chown -R labmaster:labmaster /home/labmaster/.config 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config 2>/dev/null || true

systemctl restart gdm3
sleep 4
chvt 4 || chvt 2 || chvt 1
