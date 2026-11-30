#!/bin/bash
set -x

# 1. Install Papirus modern icons & Picom compositor
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends papirus-icon-theme picom

# 2. Configure LXQt Theme to Dark Glass (Valendas / Frost) & Papirus-Dark Icons
for CONF_DIR in /home/labmaster/.config/lxqt /home/tamu-lab/.config/lxqt /etc/skel/.config/lxqt; do
    mkdir -p "$CONF_DIR"
    
    # lxqt.conf (Theme & Icons)
    cat << 'EOF' > "$CONF_DIR/lxqt.conf"
[General]
theme=frost
icon_theme=Papirus-Dark

[Environment]
BROWSER=google-chrome
EOF

    # session.conf
    cat << 'EOF' > "$CONF_DIR/session.conf"
[General]
theme=frost
window_manager=openbox

[Keyboard]
numlock=true
EOF

    # Configure modern panel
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

# 3. Configure Openbox Dark Theme & titlebar
for OB_DIR in /home/labmaster/.config/openbox /home/tamu-lab/.config/openbox /etc/skel/.config/openbox; do
    mkdir -p "$OB_DIR"
    cat << 'EOF' > "$OB_DIR/rc.xml"
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/3.4/rc" xmlns:xi="http://www.w3.org/2001/XInclude">
  <theme>
    <name>Clearlooks-Dark</name>
    <titleLayout>NLIMC</titleLayout>
    <keepBorder>yes</keepBorder>
    <animateIconify>yes</animateIconify>
    <font place="ActiveWindowTitle"><name>Sans</name><size>10</size><weight>Bold</weight></font>
    <font place="InactiveWindowTitle"><name>Sans</name><size>10</size><weight>Normal</weight></font>
  </theme>
  <desktops>
    <number>1</number>
  </desktops>
</openbox_config>
EOF
done

# 4. Configure Picom Compositor for subtle smooth shadows and transparency
mkdir -p /etc/xdg/autostart
cat << 'EOF' > /etc/xdg/autostart/picom.desktop
[Desktop Entry]
Type=Application
Name=Picom Compositor
Exec=picom --backend xrender -b
OnlyShowIn=LXQt;
EOF

# Ensure ownership
chown -R labmaster:labmaster /home/labmaster/.config 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config 2>/dev/null || true

# 5. Restart LXQt components
systemctl restart gdm3 || systemctl restart gdm
sleep 3
chvt 4 || chvt 2 || chvt 1
