#!/bin/bash
PID=$(pgrep -u labmaster lxqt-session | head -n 1)
if [ -n "$PID" ] && [ -d "/proc/$PID" ]; then
    eval $(tr '\0' '\n' < /proc/$PID/environ | grep -E '^(DBUS_SESSION_BUS_ADDRESS|XAUTHORITY|DISPLAY|XDG_RUNTIME_DIR)=' | sed 's/^/export /')
    su labmaster -c "export DISPLAY='$DISPLAY'; export XAUTHORITY='$XAUTHORITY'; export DBUS_SESSION_BUS_ADDRESS='$DBUS_SESSION_BUS_ADDRESS'; export XDG_RUNTIME_DIR='$XDG_RUNTIME_DIR'; nohup pcmanfm-qt --desktop >/tmp/pcmanfm.log 2>&1 &"
    sleep 1
    echo "Respawned pcmanfm-qt desktop!"
    cat /tmp/pcmanfm.log
fi
