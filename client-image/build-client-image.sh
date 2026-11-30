#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - CLIENT MASTER IMAGE BUILDER (FROM SCRATCH)
#  SMP Muhammadiyah 1 Jakarta
#  Builds: Ubuntu 24.04 LTS + LXQt Desktop + School Educational & CBT Suite
#  Compression: SquashFS LZ4 (Optimized for instant network booting)
# ==============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[ERROR] Skrip ini harus dijalankan sebagai root (gunakan sudo bash build-client-image.sh)${NC}"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOTFS_DIR="/tmp/musakarta-chroot"
TARGET_IMG="/srv/ltsp/images/lab-master-apps.img"
TFTP_DIR="/srv/tftp/ltsp/lab-master-apps"

echo -e "\n${CYAN}==============================================================================${NC}"
echo -e "${BOLD}${CYAN}  MEMBANGUN MASTER IMAGE KLIEN DISKLESS MUSAKARTA DARI NOL (SCRATCH BUILD)${NC}"
echo -e "${CYAN}==============================================================================${NC}"

# 1. PREREQUISITES
echo -e "\n${BOLD}[1/7] Memeriksa & Menginstal Paket Pembangun (debootstrap, squashfs-tools)...${NC}"
apt-get update -y
apt-get install -y debootstrap squashfs-tools curl wget rsync xz-utils

# Clean previous build dir
if [ -d "$ROOTFS_DIR" ]; then
    echo -e "  Membersihkan direktori build lama di $ROOTFS_DIR..."
    umount -l "$ROOTFS_DIR/dev/pts" 2>/dev/null || true
    umount -l "$ROOTFS_DIR/dev" 2>/dev/null || true
    umount -l "$ROOTFS_DIR/proc" 2>/dev/null || true
    umount -l "$ROOTFS_DIR/sys" 2>/dev/null || true
    rm -rf "$ROOTFS_DIR"
fi
mkdir -p "$ROOTFS_DIR"

# 2. DEBOOTSTRAP UBUNTU 24.04 LTS (NOBLE)
echo -e "\n${BOLD}[2/7] Mengunduh Sistem Dasar Ubuntu 24.04 LTS (Noble Numbat)...${NC}"
debootstrap --arch=amd64 noble "$ROOTFS_DIR" http://archive.ubuntu.com/ubuntu/

# Mount virtual filesystems
mount --bind /dev "$ROOTFS_DIR/dev"
mount --bind /dev/pts "$ROOTFS_DIR/dev/pts"
mount -t proc proc "$ROOTFS_DIR/proc"
mount -t sysfs sysfs "$ROOTFS_DIR/sys"

# Setup DNS in chroot
cat << 'EOF' > "$ROOTFS_DIR/etc/resolv.conf"
nameserver 8.8.8.8
nameserver 1.1.1.1
EOF

# Setup APT sources
cat << 'EOF' > "$ROOTFS_DIR/etc/apt/sources.list"
deb http://archive.ubuntu.com/ubuntu noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-security main restricted universe multiverse
EOF

# 3. INSTALL KERNEL, LXQT & DESKTOP SUITE INSIDE CHROOT
echo -e "\n${BOLD}[3/7] Menginstal Kernel Linux, LXQt Desktop, Driver & Software Sekolah...${NC}"

chroot "$ROOTFS_DIR" /bin/bash << 'CHROOT_EOF'
export DEBIAN_FRONTEND=noninteractive
apt-get update -y

# 1. Kernel, Initramfs & Network Boot support
apt-get install -y \
    linux-generic \
    initramfs-tools \
    nfs-common \
    cifs-utils \
    iproute2 \
    systemd-sysv \
    net-tools \
    iputils-ping \
    sudo \
    curl \
    wget \
    git \
    unzip \
    rsync \
    pciutils \
    usbutils \
    pulseaudio \
    pavucontrol-qt \
    alsa-utils \
    zenity \
    xdotool \
    x11-xserver-utils \
    xorg \
    python3 \
    python3-pil \
    python3-tk

# 2. Lightweight Desktop (LXQt + Openbox + SDDM / GDM3)
apt-get install -y \
    lxqt-core \
    pcmanfm-qt \
    openbox \
    qterminal \
    gdm3 \
    desktop-file-utils

# 3. Creative & Educational Applications
apt-get install -y \
    libreoffice-writer \
    libreoffice-calc \
    libreoffice-impress \
    gimp \
    inkscape \
    vlc \
    geany \
    blender

# 4. Install Google Chrome Native DEB
curl -sSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o /tmp/chrome.deb
dpkg -i /tmp/chrome.deb || apt-get install -f -y
rm -f /tmp/chrome.deb

# 5. User Account 'tamu-lab' & Autologin
id tamu-lab 2>/dev/null || useradd -m -s /bin/bash tamu-lab
echo "tamu-lab:tamu-lab" | chpasswd
usermod -aG sudo,audio,video,dialout tamu-lab

# Allow passwordless sudo for lab management
echo "tamu-lab ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/tamu-lab
chmod 440 /etc/sudoers.d/tamu-lab

# 6. GDM Autologin configuration
mkdir -p /etc/gdm3
cat << 'GDM' > /etc/gdm3/custom.conf
[daemon]
WaylandEnable=false
AutomaticLoginEnable=true
AutomaticLogin=tamu-lab
TimedLoginEnable=true
TimedLogin=tamu-lab
TimedLoginDelay=0
GDM

# 7. Timezone & Localization
ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
echo "Asia/Jakarta" > /etc/timezone

CHROOT_EOF

# 4. APPLY BRANDING, POLICIES & DESKTOP SHORTCUTS
echo -e "\n${BOLD}[4/7] Menerapkan Branding Musakarta, Kebijakan Chrome & Shortcut Aplikasi...${NC}"

# Chrome Managed Bookmarks & Homepage
mkdir -p "$ROOTFS_DIR/etc/opt/chrome/policies/managed"
cat << 'POL' > "$ROOTFS_DIR/etc/opt/chrome/policies/managed/cbt_bookmarks.json"
{
  "HomepageLocation": "https://cbt.smpmusakarta.sch.id",
  "HomepageIsNewTabPage": false,
  "RestoreOnStartup": 4,
  "RestoreOnStartupURLs": [
    "https://cbt.smpmusakarta.sch.id"
  ],
  "BookmarkBarEnabled": true,
  "ManagedBookmarks": [
    {
      "name": "Portal CBT Musakarta",
      "url": "https://cbt.smpmusakarta.sch.id"
    },
    {
      "name": "Website SMP Muhammadiyah 1",
      "url": "https://smpmusakarta.sch.id"
    },
    {
      "name": "SPMB Online",
      "url": "https://spmb.smpmusakarta.sch.id"
    }
  ],
  "TranslateEnabled": false
}
POL

# Universal Netplan for all interfaces
mkdir -p "$ROOTFS_DIR/etc/netplan"
cat << 'NET' > "$ROOTFS_DIR/etc/netplan/01-universal-dhcp.yaml"
network:
  version: 2
  renderer: networkd
  ethernets:
    all-en:
      match:
        name: "en*"
      dhcp4: true
    all-eth:
      match:
        name: "eth*"
      dhcp4: true
NET
chmod 600 "$ROOTFS_DIR/etc/netplan/01-universal-dhcp.yaml"

# Copy Wallpaper & Scripts
if [ -f "${SCRIPT_DIR}/../configs/ltsp/wallpaper.jpg" ]; then
    cp -f "${SCRIPT_DIR}/../configs/ltsp/wallpaper.jpg" "$ROOTFS_DIR/usr/share/wallpapers/musakarta.jpg"
fi

if [ -f "${SCRIPT_DIR}/../configs/ltsp/musakarta-lockscreen.py" ]; then
    cp -f "${SCRIPT_DIR}/../configs/ltsp/musakarta-lockscreen.py" "$ROOTFS_DIR/usr/local/bin/musakarta-lockscreen.py"
    chmod +x "$ROOTFS_DIR/usr/local/bin/musakarta-lockscreen.py"
fi

if [ -f "${SCRIPT_DIR}/../configs/ltsp/lab-agent.py" ]; then
    mkdir -p "$ROOTFS_DIR/etc/ltsp"
    cp -f "${SCRIPT_DIR}/../configs/ltsp/lab-agent.py" "$ROOTFS_DIR/etc/ltsp/lab-agent.py"
    chmod +x "$ROOTFS_DIR/etc/ltsp/lab-agent.py"
fi

# Configure PCManFM-Qt QuickExec=true & Shortcuts
for D in "$ROOTFS_DIR/etc/skel" "$ROOTFS_DIR/home/tamu-lab"; do
    mkdir -p "$D/Desktop" "$D/.config/pcmanfm-qt/default" "$D/.config/pcmanfm-qt/lxqt"
    
    # Configure pcmanfm-qt
    cat << 'CFG' > "$D/.config/pcmanfm-qt/default/settings.conf"
[Behavior]
QuickExec=true

[Desktop]
Wallpaper=/usr/share/wallpapers/musakarta.jpg
WallpaperMode=stretch
CFG
    cp -f "$D/.config/pcmanfm-qt/default/settings.conf" "$D/.config/pcmanfm-qt/lxqt/settings.conf"

    # Copy Educational Shortcuts
    for APP in google-chrome.desktop libreoffice-writer.desktop libreoffice-calc.desktop libreoffice-impress.desktop gimp.desktop inkscape.desktop vlc.desktop geany.desktop blender.desktop; do
        if [ -f "$ROOTFS_DIR/usr/share/applications/$APP" ]; then
            cp -f "$ROOTFS_DIR/usr/share/applications/$APP" "$D/Desktop/"
            chmod 755 "$D/Desktop/$APP"
        fi
    done
done

# Reset Machine-ID
> "$ROOTFS_DIR/etc/machine-id"
rm -f "$ROOTFS_DIR/var/lib/dbus/machine-id"
ln -sf /etc/machine-id "$ROOTFS_DIR/var/lib/dbus/machine-id"

# 5. DIET CLEANUP INSIDE CHROOT
echo -e "\n${BOLD}[5/7] Melakukan Pembersihan Cache (Diet Cleanup)...${NC}"
chroot "$ROOTFS_DIR" /bin/bash << 'CHROOT_EOF'
apt-get autoremove -y 2>/dev/null || true
apt-get clean
rm -rf /var/cache/apt/archives/*.deb /var/cache/apt/archives/partial/*
rm -rf /tmp/* /var/tmp/* /var/crash/*
rm -rf /var/log/*.gz /var/log/*.[0-9]
> /root/.bash_history
CHROOT_EOF

# 6. EXTRACT KERNEL & INITRD FOR HTTP/TFTP BOOT
echo -e "\n${BOLD}[6/7] Mengekstrak Kernel (vmlinuz) & Initramfs untuk Booting Jaringan...${NC}"
mkdir -p "$TFTP_DIR"

VMLINUZ=$(ls -1t "$ROOTFS_DIR/boot"/vmlinuz-* 2>/dev/null | head -n1)
INITRD=$(ls -1t "$ROOTFS_DIR/boot"/initrd.img-* 2>/dev/null | head -n1)

if [ -n "$VMLINUZ" ] && [ -n "$INITRD" ]; then
    cp -f "$VMLINUZ" "$TFTP_DIR/vmlinuz"
    cp -f "$INITRD" "$TFTP_DIR/initrd.img"
    chmod 644 "$TFTP_DIR/vmlinuz" "$TFTP_DIR/initrd.img"
    echo -e "  ${GREEN}✓ Kernel & Initrd berhasil disalin ke $TFTP_DIR${NC}"
else
    echo -e "  ${RED}✗ Gagal menemukan kernel di /boot${NC}"
fi

# Unmount filesystems before mksquashfs
umount -l "$ROOTFS_DIR/dev/pts" 2>/dev/null || true
umount -l "$ROOTFS_DIR/dev" 2>/dev/null || true
umount -l "$ROOTFS_DIR/proc" 2>/dev/null || true
umount -l "$ROOTFS_DIR/sys" 2>/dev/null || true

# 7. SQUASHFS COMPRESSION (LZ4)
echo -e "\n${BOLD}[7/7] Mengompresi Sistem ke Format SquashFS LZ4 ($TARGET_IMG)...${NC}"
mkdir -p /srv/ltsp/images

# Backup existing image if exists
if [ -f "$TARGET_IMG" ]; then
    mv -f "$TARGET_IMG" "${TARGET_IMG}.bak"
fi

mksquashfs "$ROOTFS_DIR" "$TARGET_IMG" -comp lz4 -b 1M -no-recovery

# Update LTSP initrd
if command -v ltsp >/dev/null 2>&1; then
    echo -e "  Memperbarui ltsp.img..."
    ltsp initrd
fi

# Cleanup build directory
echo -e "  Membersihkan temporary build directory..."
rm -rf "$ROOTFS_DIR"

IMAGE_SIZE=$(du -h "$TARGET_IMG" | awk '{print $1}')
echo -e "\n${GREEN}==============================================================================${NC}"
echo -e "${GREEN}${BOLD}  PEMBUATAN MASTER IMAGE KLIEN SELESAI & BERHASIL! 🚀${NC}"
echo -e "  Lokasi File Image : ${BOLD}${CYAN}${TARGET_IMG}${NC} (${IMAGE_SIZE})"
echo -e "  Format Kompresi   : ${BOLD}SquashFS LZ4 (Ultra-Fast Network Streaming)${NC}"
echo -e "  Kernel Jaringan   : ${BOLD}${TFTP_DIR}/vmlinuz${NC}"
echo -e "  Initrd Jaringan   : ${BOLD}${TFTP_DIR}/initrd.img${NC}"
echo -e "==============================================================================\n"
