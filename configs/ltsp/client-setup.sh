#!/bin/sh
# Client Setup for SMP Muhammadiyah 1 Jakarta (LXQt Diskless)

# 0. Guarantee local client user 'tamu-lab' exists with full /etc/skel profile (LXQt + Musakarta wallpaper + shortcuts)
if ! id tamu-lab >/dev/null 2>&1; then
    rm -rf /home/tamu-lab
    useradd -m -k /etc/skel -s /bin/bash -G audio,video,plugdev,netdev tamu-lab 2>/dev/null || true
    passwd -d tamu-lab 2>/dev/null || true
fi

if [ ! -f /home/tamu-lab/.config/pcmanfm-qt/lxqt/settings.conf ] || [ ! -d /home/tamu-lab/Desktop ] || [ -z "$(ls -A /home/tamu-lab/Desktop 2>/dev/null)" ]; then
    mkdir -p /home/tamu-lab
    cp -a /etc/skel/. /home/tamu-lab/ 2>/dev/null || true
fi

# Prevent GNOME Initial Setup wizard from ever appearing
rm -f /etc/xdg/autostart/gnome-initial-setup-first-login.desktop 2>/dev/null || true
mkdir -p /home/tamu-lab/.config
echo "yes" > /home/tamu-lab/.config/gnome-initial-setup-done
cat << 'DMRC' > /home/tamu-lab/.dmrc
[Desktop]
Session=lxqt
DMRC

# 1. Allow unprivileged userns for Chrome sandbox & sysctl
sysctl -w kernel.apparmor_restrict_unprivileged_userns=0 2>/dev/null || true
echo 0 > /proc/sys/kernel/apparmor_restrict_unprivileged_userns 2>/dev/null || true
mkdir -p /etc/sysctl.d
echo "kernel.apparmor_restrict_unprivileged_userns = 0" > /etc/sysctl.d/99-userns.conf

# 2. Suppress apport crash popups & skip 2-minute systemd-networkd-wait-online delay
systemctl stop apport 2>/dev/null || true
systemctl disable apport 2>/dev/null || true
sed -i 's/enabled=1/enabled=0/' /etc/default/apport 2>/dev/null || true
rm -f /var/crash/* 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/systemd-networkd-wait-online.service 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/NetworkManager-wait-online.service 2>/dev/null || true

# 3. GDM Autologin directly to tamu-lab with LXQt session
mkdir -p /etc/gdm3
cat << 'GDM' > /etc/gdm3/custom.conf
[daemon]
InitialSetupEnable=false
AutomaticLoginEnable=true
AutomaticLogin=tamu-lab
TimedLoginEnable=true
TimedLogin=tamu-lab
TimedLoginDelay=0
WaylandEnable=false
GDM

# 4. Hide server accounts from login screen, lock tamu-lab to LXQt
mkdir -p /var/lib/AccountsService/users
for SYSUSER in absen musakarta-labkom; do
cat << 'ACC' > "/var/lib/AccountsService/users/${SYSUSER}"
[User]
SystemAccount=true
ACC
done

cat << 'ACC2' > /var/lib/AccountsService/users/tamu-lab
[User]
Session=lxqt
XSession=lxqt
SystemAccount=false
ACC2

# 5. Disable Chrome page translation completely via Enterprise Managed Policy
mkdir -p /etc/opt/chrome/policies/managed /etc/chromium/policies/managed
cat << 'POL' > /etc/opt/chrome/policies/managed/policy.json
{
  "TranslateEnabled": false
}
POL
cp -f /etc/opt/chrome/policies/managed/policy.json /etc/chromium/policies/managed/policy.json

# 6. Configure PCManFM-Qt to DIRECTLY EXECUTE desktop shortcuts without confirmation popup (QuickExec=true)
for cfg in /home/tamu-lab/.config/pcmanfm-qt/lxqt/settings.conf \
           /home/tamu-lab/.config/pcmanfm-qt/default/settings.conf \
           /etc/skel/.config/pcmanfm-qt/lxqt/settings.conf \
           /etc/skel/.config/pcmanfm-qt/default/settings.conf; do
    mkdir -p "$(dirname "$cfg")"
    if [ -f "$cfg" ]; then
        if grep -q '\[Behavior\]' "$cfg"; then
            sed -i 's/QuickExec=false/QuickExec=true/g' "$cfg"
            grep -q 'QuickExec=true' "$cfg" || sed -i '/\[Behavior\]/a QuickExec=true' "$cfg"
        else
            printf "\n[Behavior]\nQuickExec=true\n" >> "$cfg"
        fi
    else
        printf "[Behavior]\nQuickExec=true\n" > "$cfg"
    fi
done

# 7. Ensure all Desktop shortcuts are executable and permissions correct
chmod +x /etc/skel/Desktop/*.desktop /home/tamu-lab/Desktop/*.desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab 2>/dev/null || true

# 8. Deploy Screen Lock script to /usr/local/bin
if [ -f /etc/ltsp/musakarta-lockscreen.py ]; then
    cp -f /etc/ltsp/musakarta-lockscreen.py /usr/local/bin/musakarta-lockscreen.py
    chmod +x /usr/local/bin/musakarta-lockscreen.py
fi

exit 0
