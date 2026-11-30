#!/bin/bash
curl -s -o /usr/share/backgrounds/musakarta-fhd.png http://11.11.11.188:8090/musakarta_fhd.png
chmod 644 /usr/share/backgrounds/musakarta-fhd.png

for conf in /home/labmaster/.config/pcmanfm-qt/default/settings.conf /home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf /home/tamu-lab/.config/pcmanfm-qt/default/settings.conf /home/tamu-lab/.config/pcmanfm-qt/lxqt/settings.conf /etc/skel/.config/pcmanfm-qt/default/settings.conf /etc/skel/.config/pcmanfm-qt/lxqt/settings.conf; do
    if [ -f "$conf" ]; then
        sed -i 's|Wallpaper=.*|Wallpaper=/usr/share/backgrounds/musakarta-fhd.png|' "$conf"
        sed -i 's|WallpaperMode=.*|WallpaperMode=stretch|' "$conf"
    fi
done

chown -R labmaster:labmaster /home/labmaster/.config/pcmanfm-qt
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config/pcmanfm-qt 2>/dev/null || true

# Reload pcmanfm-qt desktop cleanly
killall pcmanfm-qt 2>/dev/null || true
sleep 1
su - labmaster -c "DISPLAY=:0 nohup pcmanfm-qt --desktop >/dev/null 2>&1 &"
echo "FHD wallpaper applied!"
