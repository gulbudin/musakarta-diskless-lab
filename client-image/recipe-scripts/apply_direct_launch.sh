#!/bin/bash
set -e

echo "=== Configuring PCManFM-Qt to launch executables directly without prompt ==="

# Function to configure settings.conf
configure_pcmanfm() {
    local conf="$1"
    local dir=$(dirname "$conf")
    mkdir -p "$dir"
    touch "$conf"
    
    # Check if [Behavior] section exists
    if grep -q "^\[Behavior\]" "$conf"; then
        # Check if TrustExecutables exists
        if grep -q "TrustExecutables=" "$conf"; then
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
}

configure_pcmanfm "/home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf"
configure_pcmanfm "/etc/skel/.config/pcmanfm-qt/lxqt/settings.conf"
chown -R labmaster:labmaster /home/labmaster/.config/pcmanfm-qt

# Set executable and metadata trusted on all desktop files
for f in /home/labmaster/Desktop/*.desktop; do
    if [ -f "$f" ]; then
        chmod 755 "$f"
        chown labmaster:labmaster "$f"
        su - labmaster -c "gio set -t string '$f' metadata::trusted true 2>/dev/null || true"
        su - labmaster -c "gio set -t string '$f' metadata::trusted yes 2>/dev/null || true"
    fi
done

for f in /etc/skel/Desktop/*.desktop; do
    if [ -f "$f" ]; then
        chmod 755 "$f"
    fi
done

# Restart pcmanfm-qt desktop process as labmaster so it reloads settings.conf immediately
su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure 2>/dev/null || true"
su - labmaster -c "DISPLAY=:0 pcmanfm-qt --desktop-reload 2>/dev/null || true"

echo "=== Direct launch configuration complete ==="
grep -A 4 "\[Behavior\]" /home/labmaster/.config/pcmanfm-qt/lxqt/settings.conf || true
