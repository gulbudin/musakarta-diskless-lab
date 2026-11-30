#!/bin/bash
set -e

echo "=== CONFIGURING QUICK_EXEC GLOBALLY & FOR ALL USERS ==="

# 1. System-wide /etc/xdg
mkdir -p /etc/xdg/libfm /etc/xdg/pcmanfm-qt/lxqt
cat << 'EOF' > /etc/xdg/libfm/libfm.conf
[config]
quick_exec=1
EOF

cat << 'EOF' > /etc/xdg/pcmanfm-qt/lxqt/settings.conf
[Behavior]
quick_exec=1
launch_action=2
EOF

# 2. For /etc/skel (new users/tamu-lab)
mkdir -p /etc/skel/.config/libfm /etc/skel/.config/pcmanfm-qt/lxqt
cp /etc/xdg/libfm/libfm.conf /etc/skel/.config/libfm/libfm.conf
cp /etc/xdg/pcmanfm-qt/lxqt/settings.conf /etc/skel/.config/pcmanfm-qt/lxqt/settings.conf

# 3. For existing users (labmaster, tamu-lab)
for U in labmaster tamu-lab root; do
    HOMEDIR=$(eval echo "~$U")
    if [ -d "$HOMEDIR" ]; then
        mkdir -p "$HOMEDIR/.config/libfm" "$HOMEDIR/.config/pcmanfm-qt/lxqt"
        cp -f /etc/xdg/libfm/libfm.conf "$HOMEDIR/.config/libfm/libfm.conf"
        
        # Merge or set in lxqt/settings.conf
        CONF="$HOMEDIR/.config/pcmanfm-qt/lxqt/settings.conf"
        if [ -f "$CONF" ]; then
            if grep -q "\[Behavior\]" "$CONF"; then
                sed -i '/\[Behavior\]/a quick_exec=1\nlaunch_action=2' "$CONF"
            else
                echo -e "\n[Behavior]\nquick_exec=1\nlaunch_action=2" >> "$CONF"
            fi
        else
            cp -f /etc/xdg/pcmanfm-qt/lxqt/settings.conf "$CONF"
        fi
        
        # Mark all desktop files as executable & trusted
        if [ -d "$HOMEDIR/Desktop" ]; then
            chmod +x "$HOMEDIR/Desktop/"*.desktop 2>/dev/null || true
            for F in "$HOMEDIR/Desktop/"*.desktop; do
                [ -f "$F" ] || continue
                gio set "$F" metadata::trusted true 2>/dev/null || true
                gio set "$F" metadata::trusted yes 2>/dev/null || true
            done
        fi
        
        chown -R "$U:$U" "$HOMEDIR/.config" 2>/dev/null || true
        chown -R "$U:$U" "$HOMEDIR/Desktop" 2>/dev/null || true
    fi
done

# 4. Restart pcmanfm-qt desktop cleanly without losing wallpaper/session
killall -9 pcmanfm-qt 2>/dev/null || true
sleep 1
su - labmaster -c "DISPLAY=:0 pcmanfm-qt --desktop --profile=lxqt &" 2>/dev/null || true

echo "=== QUICK_EXEC CONFIGURED SUCCESSFULLY ==="
