#!/bin/bash
set -x

rm -f /home/labmaster/.config/lxqt/panel.conf /home/tamu-lab/.config/lxqt/panel.conf /etc/skel/.config/lxqt/panel.conf

# Set modern theme frost in lxqt.conf and session.conf
for CONF_DIR in /home/labmaster/.config/lxqt /home/tamu-lab/.config/lxqt /etc/skel/.config/lxqt; do
    mkdir -p "$CONF_DIR"
    cat << 'EOF' > "$CONF_DIR/lxqt.conf"
[General]
theme=frost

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
done

chown -R labmaster:labmaster /home/labmaster/.config 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/.config 2>/dev/null || true

systemctl restart gdm3
sleep 4
chvt 4 || chvt 2 || chvt 1
