#!/bin/bash
for U in labmaster tamu-lab; do
    D="/home/$U/.config/pcmanfm-qt/default"
    mkdir -p "$D"
    CONF="$D/settings.conf"
    touch "$CONF"
    if grep -q "launch_action" "$CONF"; then
        sed -i 's/^launch_action=.*/launch_action=2/' "$CONF"
    else
        echo -e "\n[Behavior]\nlaunch_action=2" >> "$CONF"
    fi
    chown -R $U:$U "/home/$U/.config"
    for F in /home/$U/Desktop/*.desktop; do
        chmod +x "$F"
        su - $U -c "gio set '$F' metadata::trusted true" 2>/dev/null || true
        su - $U -c "gio set '$F' metadata::trusted yes" 2>/dev/null || true
    done
done

mkdir -p /etc/skel/.config/pcmanfm-qt/default
echo -e "\n[Behavior]\nlaunch_action=2" >> /etc/skel/.config/pcmanfm-qt/default/settings.conf
chmod +x /etc/skel/Desktop/*.desktop 2>/dev/null || true

su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure" 2>/dev/null || true
echo "DESKTOP EXECUTE PROMPT FIXED"
