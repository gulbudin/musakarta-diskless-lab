#!/bin/bash
killall pcmanfm-qt 2>/dev/null || true
sleep 1

# Check wallpaper path
WALLPAPER="/usr/share/backgrounds/musakarta-lab-blue.png"
if [ ! -f "$WALLPAPER" ]; then
    WALLPAPER=$(find /usr/share/backgrounds/ -name "*musakarta*" | head -n 1)
fi

echo "Using wallpaper: $WALLPAPER"

# Set in both settings.conf files
for conf in /home/labmaster/.config/pcmanfm-qt/default/settings.conf /home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf; do
    if [ -f "$conf" ]; then
        if grep -q "\[Desktop\]" "$conf"; then
            sed -i "s|Wallpaper=.*|Wallpaper=$WALLPAPER|" "$conf"
            sed -i "s|WallpaperMode=.*|WallpaperMode=stretch|" "$conf"
        else
            cat << WCONF >> "$conf"

[Desktop]
Wallpaper=$WALLPAPER
WallpaperMode=stretch
WCONF
        fi
    fi
done

chown -R labmaster:labmaster /home/labmaster/.config/pcmanfm-qt

# Start desktop as labmaster
su - labmaster -c "DISPLAY=:0 nohup pcmanfm-qt --desktop >/dev/null 2>&1 &"
sleep 2
