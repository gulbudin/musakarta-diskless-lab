#!/bin/bash
set -x

mkdir -p /opt/musakarta-exambrowser /usr/share/backgrounds /usr/share/pixmaps /usr/share/icons/hicolor/512x512/apps
wget -qO /opt/musakarta-exambrowser/app_icon.png http://11.11.11.188:8090/app_icon.png
wget -qO /usr/share/pixmaps/musakarta-exambrowser.png http://11.11.11.188:8090/app_icon.png
wget -qO /usr/share/icons/hicolor/512x512/apps/musakarta-exambrowser.png http://11.11.11.188:8090/app_icon.png
wget -qO /usr/share/backgrounds/musakarta-bg.jpg http://11.11.11.188:8090/wallpaper.jpg
chmod 644 /opt/musakarta-exambrowser/app_icon.png /usr/share/backgrounds/musakarta-bg.jpg

wget -qO /opt/musakarta-exambrowser/musakarta-exambrowser http://11.11.11.188:8090/musakarta-exambrowser
chmod 755 /opt/musakarta-exambrowser/musakarta-exambrowser

for U in labmaster tamu-lab; do
    if [ -f "/var/lib/AccountsService/users/$U" ]; then
        sed -i 's/^Session=.*/Session=lxqt/' "/var/lib/AccountsService/users/$U"
        sed -i 's/^XSession=.*/XSession=lxqt/' "/var/lib/AccountsService/users/$U"
    fi
done

cat << 'GDMCONF' > /etc/gdm3/custom.conf
[daemon]
WaylandEnable=false
AutomaticLoginEnable=true
AutomaticLogin=labmaster

[security]

[xdmcp]

[chooser]

[debug]
GDMCONF

for DESK_DIR in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    mkdir -p "$DESK_DIR"
    cat << 'DT1' > "$DESK_DIR/ExamBrowser SPMB.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=ExamBrowser SPMB
Comment=Musakarta ExamBrowser SPMB (Lockdown Mode)
Exec=/opt/musakarta-exambrowser/musakarta-exambrowser --mode spmb
Icon=/opt/musakarta-exambrowser/app_icon.png
Terminal=false
Categories=Education;
StartupNotify=true
DT1

    cat << 'DT2' > "$DESK_DIR/ExamBrowser MyCBT.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=ExamBrowser MyCBT
Comment=Musakarta ExamBrowser MyCBT (Lockdown Mode)
Exec=/opt/musakarta-exambrowser/musakarta-exambrowser --mode mycbt
Icon=/opt/musakarta-exambrowser/app_icon.png
Terminal=false
Categories=Education;
StartupNotify=true
DT2
    chmod +x "$DESK_DIR"/*.desktop
done

chown -R labmaster:labmaster /home/labmaster/Desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/Desktop 2>/dev/null || true

for CONF_DIR in /home/labmaster/.config/pcmanfm-qt/lxqt /home/tamu-lab/.config/pcmanfm-qt/lxqt /etc/skel/.config/pcmanfm-qt/lxqt; do
    mkdir -p "$CONF_DIR"
    cat << 'PCMAN' > "$CONF_DIR/settings.conf"
[General]
Terminal=qterminal

[Desktop]
Wallpaper=/usr/share/backgrounds/musakarta-bg.jpg
WallpaperMode=stretch
BgColor=#0d1b2a
FgColor=#ffffff
ShadowColor=#000000
Font="Sans,10,-1,5,50,0,0,0,0,0"
ShowHidden=false
ShowThumbnails=true
SortOrder=ascending
SortColumn=name
GridSpacing=10
IconSize=48
PCMAN
done

chown -R labmaster:labmaster /home/labmaster/.config 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config 2>/dev/null || true

echo 'LXQT_SETUP_DONE' > /tmp/lxqt_setup.status
systemctl restart gdm3 || systemctl restart gdm
sleep 4
chvt 1 || chvt 2 || chvt 4
