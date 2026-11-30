#!/bin/bash
set -e

# Update both default and lxqt configs
for dir in /home/labmaster/.config/pcmanfm-qt/default /home/labmaster/.config/pcmanfm-qt/lxqt /etc/skel/.config/pcmanfm-qt/default /etc/skel/.config/pcmanfm-qt/lxqt; do
    mkdir -p "$dir"
    conf="$dir/settings.conf"
    
    # Check if [Behavior] section exists
    if [ -f "$conf" ] && grep -q "^\[Behavior\]" "$conf"; then
        # Replace or add TrustExecutables
        if grep -q "TrustExecutables" "$conf"; then
            sed -i 's/TrustExecutables=.*/TrustExecutables=true/' "$conf"
        else
            sed -i '/^\[Behavior\]/a TrustExecutables=true' "$conf"
        fi
    else
        cat << 'EOF' >> "$conf"

[Behavior]
TrustExecutables=true
EOF
    fi
done

chown -R labmaster:labmaster /home/labmaster/.config/pcmanfm-qt

# Kill any existing dialog or modal
killall -9 turbowarp-desktop 2>/dev/null || true

# Restart pcmanfm-qt desktop cleanly
killall pcmanfm-qt 2>/dev/null || true
sleep 1
su - labmaster -c "DISPLAY=:0 nohup pcmanfm-qt --desktop >/dev/null 2>&1 &"

echo "=== VERIFY DEFAULT CONFIG ==="
cat /home/labmaster/.config/pcmanfm-qt/default/settings.conf | grep -A 3 "\[Behavior\]"
echo "=== VERIFY LXQT CONFIG ==="
cat /home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf | grep -A 3 "\[Behavior\]"
