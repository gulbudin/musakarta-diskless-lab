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

# 2. Suppress apport crash popups, skip wait-online delay, and DISABLE auto-sleep/suspend/screensaver/DPMS
systemctl stop apport 2>/dev/null || true
systemctl disable apport 2>/dev/null || true
sed -i 's/enabled=1/enabled=0/' /etc/default/apport 2>/dev/null || true
rm -f /var/crash/* 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/systemd-networkd-wait-online.service 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/NetworkManager-wait-online.service 2>/dev/null || true

# Disable sleep, suspend, hibernate on diskless clients (prevents NFS freeze/disconnect)
ln -sf /dev/null /etc/systemd/system/sleep.target 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/suspend.target 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/hibernate.target 2>/dev/null || true
ln -sf /dev/null /etc/systemd/system/hybrid-sleep.target 2>/dev/null || true

mkdir -p /etc/systemd/logind.conf.d
cat << 'LOGIND' > /etc/systemd/logind.conf.d/99-lab-nosleep.conf
[Login]
IdleAction=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
LOGIND

# Disable xscreensaver & Xorg DPMS screen blanking in LXQt session
rm -f /etc/xdg/autostart/lxqt-xscreensaver-autostart.desktop \
      /etc/xdg/autostart/org.gnome.SettingsDaemon.Power.desktop \
      /etc/xdg/autostart/org.gnome.SettingsDaemon.ScreensaverProxy.desktop 2>/dev/null || true
mkdir -p /etc/xdg/autostart
cat << 'NODPMS' > /etc/xdg/autostart/lab-no-dpms.desktop
[Desktop Entry]
Type=Application
Name=Disable Lab Screen Blanking
Exec=/bin/sh -c "sleep 2; xset s off; xset -dpms; xset s noblank"
Hidden=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
NODPMS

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

# 5. Chrome Zero-Popup Enterprise Policy + First Run skip + No Keyring prompt
mkdir -p /etc/opt/chrome/policies/managed /etc/chromium/policies/managed
cat << 'POL' > /etc/opt/chrome/policies/managed/policy.json
{
  "TranslateEnabled": false,
  "DefaultBrowserSettingEnabled": false,
  "MetricsReportingEnabled": false,
  "BrowserSignin": 0,
  "SyncDisabled": true,
  "PromotionalTabsEnabled": false,
  "WelcomePageOnOSUpgradeEnabled": false,
  "PrivacySandboxPromptEnabled": false,
  "PrivacySandboxAdMeasurementEnabled": false,
  "PrivacySandboxSiteEnabledAdsEnabled": false,
  "PrivacySandboxAdTopicsEnabled": false,
  "PasswordManagerEnabled": false,
  "AutofillAddressEnabled": false,
  "AutofillCreditCardEnabled": false,
  "SuppressUnsupportedOSWarning": true
}
POL
cp -f /etc/opt/chrome/policies/managed/policy.json /etc/chromium/policies/managed/policy.json

# Pre-create Chrome 'First Run' sentinel so Chrome opens directly without welcome/default-browser wizard
mkdir -p /home/tamu-lab/.config/google-chrome /etc/skel/.config/google-chrome
touch /home/tamu-lab/.config/google-chrome/"First Run" /etc/skel/.config/google-chrome/"First Run"

# Patch Chrome .desktop launchers to skip keyring, first-run, and default-browser prompts
CHROME_FLAGS="--no-first-run --no-default-browser-check --password-store=basic --disable-sync --noerrdialogs"
for DESK in /home/tamu-lab/Desktop/google-chrome.desktop \
            /etc/skel/Desktop/google-chrome.desktop \
            /usr/share/applications/google-chrome.desktop; do
    if [ -f "$DESK" ]; then
        sed -i "s|Exec=/usr/bin/google-chrome-stable %U|Exec=/usr/bin/google-chrome-stable ${CHROME_FLAGS} %U|g" "$DESK"
        sed -i "s|Exec=/usr/bin/google-chrome-stable$|Exec=/usr/bin/google-chrome-stable ${CHROME_FLAGS}|g" "$DESK"
    fi
done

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
if [ -f /etc/ltsp/musakarta-scratch3.svg ]; then
    mkdir -p /usr/share/icons/hicolor/scalable/apps
    cp -f /etc/ltsp/musakarta-scratch3.svg /usr/share/icons/hicolor/scalable/apps/musakarta-scratch3.svg
    chmod 644 /usr/share/icons/hicolor/scalable/apps/musakarta-scratch3.svg
    for sf in /etc/skel/Desktop/scratch3.desktop /home/tamu-lab/Desktop/scratch3.desktop; do
        [ -f "$sf" ] && sed -i 's|^Icon=.*|Icon=/usr/share/icons/hicolor/scalable/apps/musakarta-scratch3.svg|' "$sf"
    done
fi
chmod +x /etc/skel/Desktop/*.desktop /home/tamu-lab/Desktop/*.desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab 2>/dev/null || true

# 8. Deploy Screen Lock script to /usr/local/bin
if [ -f /etc/ltsp/musakarta-lockscreen.py ]; then
    cp -f /etc/ltsp/musakarta-lockscreen.py /usr/local/bin/musakarta-lockscreen.py
    chmod +x /usr/local/bin/musakarta-lockscreen.py
fi

# 9. Auto-enable Veyon Service in background (auto-detect boot server IP from nfsroot)
BOOT_SRV=$(grep -o 'nfsroot=[0-9.]*' /proc/cmdline 2>/dev/null | head -n1 | cut -d= -f2)
[ -z "$BOOT_SRV" ] && BOOT_SRV="192.168.20.186"
(sleep 8; curl -sSL "http://${BOOT_SRV}:8080/ltsp/veyon-client/setup-veyon-client.sh" | sh) >/tmp/veyon-client.log 2>&1 &

# 10. Auto-fix missing VGA/DP EDID (0mm x 0mm stuck at 640x480/800x600/1024x768 -> 1366x768)
cat << 'EOF' > /usr/local/bin/musakarta-fix-resolution.sh
#!/bin/sh
sleep 2
for line in $(xrandr 2>/dev/null | awk '/ connected / && /0mm x 0mm/ {print $1}'); do
    cur=$(xrandr 2>/dev/null | awk -v out="$line" '$1==out {found=1; next} found && /\*/ {print $1; exit}')
    case "$cur" in
        640x480|800x600|1024x768|"")
            xrandr --newmode "1366x768_60" 85.50 1366 1436 1579 1792 768 771 774 798 +hsync +vsync 2>/dev/null || true
            xrandr --addmode "$line" "1366x768_60" 2>/dev/null || true
            xrandr --output "$line" --mode "1366x768_60" 2>/dev/null || true
            ;;
    esac
done
EOF
chmod +x /usr/local/bin/musakarta-fix-resolution.sh

cat << 'EOF' > /etc/xdg/autostart/musakarta-fix-resolution.desktop
[Desktop Entry]
Type=Application
Name=Musakarta Fix Missing EDID Resolution
Exec=/usr/local/bin/musakarta-fix-resolution.sh
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF

exit 0
