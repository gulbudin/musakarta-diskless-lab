#!/bin/bash
{
    echo "=== LXQT USER CONFIG ==="
    ls -la /home/labmaster/.config/lxqt/
    echo "=== LXQT SYSTEM CONFIG ==="
    ls -la /etc/xdg/lxqt/
    echo "=== CURRENT PANEL CONF ==="
    cat /home/labmaster/.config/lxqt/panel.conf 2>/dev/null | head -n 35
    echo "=== PROCESSES ==="
    ps -ef | grep -E "lxqt|openbox|pcmanfm"
} | curl -s -X POST --data-binary @- http://11.11.11.188:8090/upload_log.php
