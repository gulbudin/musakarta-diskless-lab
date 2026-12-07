#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - MASTER SERVER INSTALLER
#  SMP Muhammadiyah 1 Jakarta
#  Compatible with: Ubuntu 24.04 LTS & Ubuntu 22.04 LTS
# ==============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

clear
cat << "EOF"
  __  __                 _              _        
 |  \/  |_   _ ___  __ _| | ____ _ _ __| |_ __ _ 
 | |\/| | | | / __|/ _` | |/ / _` | '__| __/ _` |
 | |  | | |_| \__ \ (_| |   < (_| | |  | || (_| |
 |_|  |_|\__,_|___/\__,_|_|\_\__,_|_|   \__\__,_|
                                                 
   DISKLESS LABORATORY SYSTEM - SMP MUHAMMADIYAH 1 JAKARTA
   One-Click Server Deployment & Management
==============================================================================
EOF

if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[ERROR] Skrip ini harus dijalankan sebagai root (gunakan sudo bash install.sh)${NC}"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ------------------------------------------------------------------------------
# 1. NETWORK & INTERFACE DETECTION
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[1/8] Mendeteksi Konfigurasi Jaringan Server...${NC}"

DEFAULT_IFACE=$(ip route | grep default | awk '{print $5}' | head -n1)
if [ -z "$DEFAULT_IFACE" ]; then
    DEFAULT_IFACE=$(ip -br link | grep -v 'lo' | awk '{print $1}' | head -n1)
fi

CURRENT_IP=$(ip -4 addr show "$DEFAULT_IFACE" 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -n1)
if [ -z "$CURRENT_IP" ]; then
    CURRENT_IP="11.11.11.188"
fi

echo -e "  Interface Jaringan Terdeteksi : ${BOLD}${GREEN}${DEFAULT_IFACE}${NC}"
echo -e "  Alamat IP Server Terdeteksi   : ${BOLD}${GREEN}${CURRENT_IP}${NC}"

read -p "Gunakan interface ini [$DEFAULT_IFACE]? (tekan Enter untuk setuju): " USER_IFACE
IFACE=${USER_IFACE:-$DEFAULT_IFACE}

read -p "Gunakan IP ini sebagai IP Server Diskless [$CURRENT_IP]? (tekan Enter): " USER_IP
SERVER_IP=${USER_IP:-$CURRENT_IP}

# Hitung subnet basis (misal 11.11.11.0)
SUBNET_PREFIX=$(echo "$SERVER_IP" | cut -d'.' -f1-3)
SUBNET_BASE="${SUBNET_PREFIX}.0"
SUBNET_BCAST="${SUBNET_PREFIX}.255"

echo -e "  -> Interface Aktif : ${BOLD}${CYAN}${IFACE}${NC}"
echo -e "  -> Server IP       : ${BOLD}${CYAN}${SERVER_IP}${NC}"
echo -e "  -> Subnet Lab      : ${BOLD}${CYAN}${SUBNET_BASE}/24${NC} (Broadcast: ${SUBNET_BCAST})"

# ------------------------------------------------------------------------------
# 2. REPOSITORY & PACKAGE INSTALLATION
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[2/8] Menambahkan Repositori LTSP & Menginstal Paket Dependensi...${NC}"
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y software-properties-common curl git wget unzip gnupg2 ca-certificates lsb-release

# Add LTSP PPA
if ! grep -q "^deb .*ltsp/ppa" /etc/apt/sources.list /etc/apt/sources.list.d/* 2>/dev/null; then
    echo -e "  Menambahkan PPA LTSP..."
    add-apt-repository ppa:ltsp/ppa -y
fi

apt-get update -y

echo -e "  Menginstal paket inti LTSP, Dnsmasq, NFS, Nginx, PHP, dan Tools..."
apt-get install -y \
    ltsp \
    dnsmasq \
    nfs-kernel-server \
    nginx \
    squashfs-tools \
    ipxe \
    wakeonlan \
    rsync \
    busybox-static \
    python3 \
    python3-pil \
    python3-tk \
    php-fpm \
    php-cli \
    php-sqlite3 \
    php-mbstring \
    php-xml \
    php-curl \
    php-zip \
    php-bcmath \
    php-intl \
    composer

# Deteksi versi PHP yang terpasang (kompatibel Ubuntu 24.04 / 26.04)
PHP_VER=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
echo -e "  PHP terdeteksi: ${BOLD}${PHP_VER}${NC}"

# Server tidak boleh tidur/suspend (penting untuk Ubuntu Desktop)
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target 2>/dev/null || true

# ------------------------------------------------------------------------------
# 3. DIRECTORY STRUCTURE SETUP
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[3/8] Membuat Struktur Direktori Server...${NC}"
mkdir -p /srv/ltsp/images
mkdir -p /srv/tftp/ltsp/lab-master-apps
mkdir -p /etc/ltsp
mkdir -p /etc/dnsmasq.d
mkdir -p /opt/lab-panel

# ------------------------------------------------------------------------------
# 4. DEPLOY CONFIGURATIONS
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[4/8] Memasang Konfigurasi Sistem, DNSMasq, NFS & iPXE...${NC}"

# 1. DNSMasq Interface & Proxy DHCP
cat << EOF > /etc/dnsmasq.d/90-lab-interface.conf
interface=${IFACE}
bind-dynamic
EOF

cat << EOF > /etc/dnsmasq.d/ltsp-dnsmasq.conf
port=0
enable-tftp
tftp-root=/srv/tftp
dhcp-option=option:dns-server,8.8.8.8
dhcp-match=set:X86PC,option:client-arch,0
dhcp-match=set:X86-64_EFI,option:client-arch,7
dhcp-match=set:X86-64_EFI,option:client-arch,9
dhcp-mac=set:rpi,b8:27:eb:*:*:*
dhcp-mac=set:rpi,dc:a6:32:*:*:*
dhcp-mac=set:rpi,e4:5f:01:*:*:*
# Gigabyte legacy BIOS PXE ROMs have broken UNDI RX with undionly.kpxe; serve native ipxe.pxe for them
dhcp-mac=set:gigabyte,90:2b:34:*:*:*
dhcp-match=set:ipxe-http,175,19
dhcp-match=set:ipxe-menu,175,39
dhcp-match=set:ipxe-pxe,175,33
dhcp-match=set:ipxe-bzimage,175,24
dhcp-match=set:ipxe-efi,175,36
tag-if=set:ipxe,tag:ipxe-http,tag:ipxe-menu,tag:ipxe-pxe,tag:ipxe-bzimage
tag-if=set:ipxe,tag:ipxe-http,tag:ipxe-menu,tag:ipxe-efi
dhcp-range=set:proxy,${SUBNET_BASE},proxy,255.255.255.0
log-dhcp
pxe-service=tag:proxy,tag:!ipxe,tag:gigabyte,X86PC,"LTSP BIOS",ltsp/ipxe.pxe
pxe-service=tag:proxy,tag:!ipxe,tag:!gigabyte,X86PC,"LTSP BIOS",ltsp/undionly.kpxe
pxe-service=tag:proxy,tag:ipxe,X86PC,"LTSP Linux",ltsp/bridge.ipxe
pxe-service=tag:proxy,tag:!ipxe,X86-64_EFI,"LTSP UEFI",ltsp/snponly.efi
pxe-service=tag:proxy,tag:ipxe,X86-64_EFI,"LTSP Linux UEFI",ltsp/bridge.ipxe
dhcp-boot=tag:ipxe,ltsp/bridge.ipxe
EOF

# 2. NFS Exports
cat << EOF > /etc/exports
/srv/ltsp *(ro,async,no_subtree_check,no_root_squash,insecure,crossmnt)
/srv/tftp/ltsp *(ro,async,no_subtree_check,no_root_squash,insecure,crossmnt)
EOF
exportfs -ra 2>/dev/null || true

# 3. LTSP Configurations
cp -f "${SCRIPT_DIR}/configs/ltsp/ltsp.conf" /etc/ltsp/ltsp.conf
cp -f "${SCRIPT_DIR}/configs/ltsp/client-setup.sh" /etc/ltsp/client-setup.sh
cp -f "${SCRIPT_DIR}/configs/ltsp/lab-agent.py" /etc/ltsp/lab-agent.py
cp -f "${SCRIPT_DIR}/configs/ltsp/musakarta-lockscreen.py" /etc/ltsp/musakarta-lockscreen.py
cp -f "${SCRIPT_DIR}/configs/ltsp/musakarta-scratch3.svg" /etc/ltsp/musakarta-scratch3.svg 2>/dev/null || true
cp -f "${SCRIPT_DIR}/configs/ltsp/musakarta-exambrowser" /etc/ltsp/musakarta-exambrowser 2>/dev/null || true
cp -f "${SCRIPT_DIR}/configs/ltsp/wallpaper.jpg" /etc/ltsp/wallpaper.jpg
cp -f "${SCRIPT_DIR}/configs/ltsp/wallpaper.jpg" /srv/ltsp/wallpaper_fhd.png

chmod +x /etc/ltsp/client-setup.sh
chmod +x /etc/ltsp/lab-agent.py
chmod +x /etc/ltsp/musakarta-lockscreen.py
[ -f /etc/ltsp/musakarta-exambrowser ] && chmod +x /etc/ltsp/musakarta-exambrowser

# 4. iPXE Boot Scripts (Updated with SERVER_IP & auto-retry)
cat << EOF > /srv/tftp/ltsp/bridge.ipxe
#!ipxe
isset \${proxydhcp/dhcp-server} && set bootserver \${proxydhcp/dhcp-server} || set bootserver \${next-server}
:retry_chain
chain http://\${bootserver}:8080/ltsp/ltsp.ipxe || goto chain_wait
:chain_wait
echo Koneksi ke server boot terputus, mencoba ulang dalam 2 detik...
sleep 2
goto retry_chain
EOF

cat << EOF > /srv/tftp/ltsp/ltsp.ipxe
#!ipxe
# LTSP iPXE - Resilient Auto-Retry Boot (SMP Muhammadiyah 1 Jakarta)

set img lab-master-apps
set srv ${SERVER_IP}
set cmdline_ltsp BOOTIF=01-\${mac:hexhyp}
set cmdline_method root=/dev/nfs nfsroot=\${srv}:/srv/ltsp ltsp.image=images/\${img}.img loop.max_part=9
set cmdline \${cmdline_method} \${cmdline_ltsp}

:boot_retry
imgfree
kernel http://${SERVER_IP}:8080/ltsp/\${img}/vmlinuz initrd=ltsp.img initrd=initrd.img \${cmdline} || goto net_retry
initrd http://${SERVER_IP}:8080/ltsp/ltsp.img || goto net_retry
initrd http://${SERVER_IP}:8080/ltsp/\${img}/initrd.img || goto net_retry
boot || goto net_retry

:net_retry
echo Unduhan boot terputus, mencoba ulang otomatis dalam 2 detik...
imgfree
sleep 2
goto boot_retry
EOF

if [ -f /usr/lib/ipxe/undionly.kpxe ]; then
    cp -f /usr/lib/ipxe/undionly.kpxe /srv/tftp/ltsp/undionly.kpxe
fi
if [ -f /usr/lib/ipxe/snponly.efi ]; then
    cp -f /usr/lib/ipxe/snponly.efi /srv/tftp/ltsp/snponly.efi
fi
if [ -f "${SCRIPT_DIR}/configs/ipxe/ipxe.pxe" ]; then
    cp -f "${SCRIPT_DIR}/configs/ipxe/ipxe.pxe" /srv/tftp/ltsp/ipxe.pxe
fi

# 5. Nginx VHosts (Port 8090 & Port 8080)
cp -f "${SCRIPT_DIR}/configs/nginx/lab-panel.conf" /etc/nginx/sites-available/lab-panel
sed -i "s#php/php[0-9.]*-fpm.sock#php/php${PHP_VER}-fpm.sock#" /etc/nginx/sites-available/lab-panel
rm -f /etc/nginx/sites-enabled/default
cp -f "${SCRIPT_DIR}/configs/nginx/ltsp-boot.conf" /etc/nginx/sites-available/ltsp-boot

ln -sf /etc/nginx/sites-available/lab-panel /etc/nginx/sites-enabled/lab-panel
ln -sf /etc/nginx/sites-available/ltsp-boot /etc/nginx/sites-enabled/ltsp-boot

# ------------------------------------------------------------------------------
# 5. DEPLOY WEB ADMIN PANEL (LARAVEL 12 + FILAMENT V5)
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[5/8] Memasang & Mengonfigurasi Web Panel Admin di /opt/lab-panel...${NC}"

mkdir -p /opt/lab-panel/app
cp -r "${SCRIPT_DIR}/web-panel/"* /opt/lab-panel/app/
cp -r "${SCRIPT_DIR}/web-panel/".[!.]* /opt/lab-panel/app/ 2>/dev/null || true

cd /opt/lab-panel/app

# Sesuaikan IP / subnet yang di-hardcode di panel dengan jaringan server ini
GATEWAY_IP=$(ip route | awk '/default/ {print $3; exit}')
echo -e "  Menyesuaikan panel ke jaringan ${SUBNET_PREFIX}.0/24 (gateway ${GATEWAY_IP})..."
find app resources routes -type f \( -name '*.php' \) -print0 | xargs -0 sed -i \
    -e "s/11\.11\.11\.188/${SERVER_IP}/g" \
    -e "s/11\.11\.11\.255/${SUBNET_BCAST}/g" \
    -e "s/11\.11\.11\.182/${SERVER_IP}/g" \
    -e "s/'11\.11\.11\.1'/'${GATEWAY_IP}'/g" \
    -e "s/11\.11\.11\./${SUBNET_PREFIX}./g"
sed -i "s#^APP_URL=.*#APP_URL=http://${SERVER_IP}:8090#" .env.example

if [ ! -f .env ]; then
    cp .env.example .env
fi

# Ensure SQLite DB exists
mkdir -p /opt/lab-panel/app/database
if [ ! -f /opt/lab-panel/app/database/database.sqlite ]; then
    touch /opt/lab-panel/app/database/database.sqlite
fi

# Direktori runtime Laravel (isinya di-gitignore, jadi harus dibuat)
mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
export COMPOSER_ALLOW_SUPERUSER=1

# Install Composer dependencies if vendor does not exist
if [ ! -d /opt/lab-panel/app/vendor ]; then
    echo -e "  Mengunduh & menginstal dependensi Composer..."
    composer install --no-dev --optimize-autoloader --quiet || composer install --no-dev --optimize-autoloader
fi

# Key generation if not set
php artisan key:generate --force --quiet

# Publish Filament CSS/JS/font assets
php artisan filament:assets --quiet || php artisan filament:assets

# Database migrations
php artisan migrate --force --quiet

# Buat akun admin default (idempotent)
php artisan tinker --execute="\App\Models\User::updateOrCreate(['email'=>'admin@musakarta.sch.id'],['name'=>'Admin Musakarta','password'=>\Illuminate\Support\Facades\Hash::make('P4stibis@')]);" >/dev/null 2>&1 \
    && echo -e "  ${GREEN}✓ Akun admin@musakarta.sch.id siap${NC}" \
    || echo -e "  ${YELLOW}⚠ Gagal membuat akun admin, jalankan: php artisan make:filament-user${NC}"

# Set permissions
chown -R www-data:www-data /opt/lab-panel
chmod -R 775 /opt/lab-panel/app/storage /opt/lab-panel/app/bootstrap/cache /opt/lab-panel/app/database
chmod 664 /opt/lab-panel/app/database/database.sqlite 2>/dev/null || true

php artisan view:clear --quiet
php artisan config:clear --quiet

# ------------------------------------------------------------------------------
# 6. APPLY LTSP PATCHES, ENSURE CLIENT USER & BUILD LTSP.IMG
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[6/8] Menerapkan Patch LTSP, Menyiapkan User Klien (tamu-lab) & Membangun ltsp.img...${NC}"

# Pastikan user tamu-lab ada di server agar ikut masuk ke ltsp.img untuk autologin klien
if ! id tamu-lab >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G audio,video,plugdev,netdev tamu-lab
    echo "tamu-lab:tamu-lab" | chpasswd
    echo -e "  ${GREEN}✓ User klien 'tamu-lab' dibuat${NC}"
fi

if [ -f "${SCRIPT_DIR}/configs/patches/patch_dm.py" ]; then
    python3 "${SCRIPT_DIR}/configs/patches/patch_dm.py" 2>/dev/null || true
fi

cd /root
ltsp initrd

# ------------------------------------------------------------------------------
# 7. RESTART & VERIFY SYSTEM SERVICES
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[7/8] Mengaktifkan & Merestart Seluruh Service Server...${NC}"

# dnsmasq menyediakan TFTP sendiri; matikan tftpd-hpa agar port 69 tidak bentrok
systemctl disable --now tftpd-hpa tftpd-hpa.socket 2>/dev/null || true
systemctl mask tftpd-hpa 2>/dev/null || true
pkill in.tftpd 2>/dev/null || true
systemctl daemon-reload
systemctl enable dnsmasq nfs-kernel-server nginx php${PHP_VER}-fpm
systemctl restart dnsmasq
systemctl restart nfs-kernel-server
systemctl restart php${PHP_VER}-fpm
systemctl restart nginx

# ------------------------------------------------------------------------------
# 8. MASTER IMAGE VERIFICATION & SUMMARY
# ------------------------------------------------------------------------------
echo -e "\n${CYAN}${BOLD}[8/8] Memeriksa Master Image OS Klien...${NC}"

IMAGE_PATH="/srv/ltsp/images/lab-master-apps.img"
if [ -f "$IMAGE_PATH" ]; then
    IMAGE_SIZE=$(du -h "$IMAGE_PATH" | awk '{print $1}')
    echo -e "  ${GREEN}✓ Master image ditemukan: ${IMAGE_PATH} (${IMAGE_SIZE})${NC}"
else
    echo -e "  ${YELLOW}⚠ Master image '${IMAGE_PATH}' belum ditemukan.${NC}"
    echo -e "  Untuk melengkapi sistem, Anda dapat memilih salah satu cara berikut:"
    echo -e "    1. ${BOLD}Unduh pre-built image (~5.6 GB)${NC}:"
    echo -e "       bash ${SCRIPT_DIR}/client-image/download-image.sh"
    echo -e "    2. ${BOLD}Bangun image dari awal (Scratch Build)${NC}:"
    echo -e "       bash ${SCRIPT_DIR}/client-image/build-client-image.sh"
fi

echo -e "\n${GREEN}==============================================================================${NC}"
echo -e "${GREEN}${BOLD}  INSTALLASI SERVER LAB DISKLESS MUSAKARTA SELESAI & BERHASIL! 🚀${NC}"
echo -e "${GREEN}==============================================================================${NC}"
echo -e "  Alamat Web Panel Admin : ${BOLD}${CYAN}http://${SERVER_IP}:8090/admin${NC}"
echo -e "  Akun Login Default     : ${BOLD}admin@musakarta.sch.id${NC}"
echo -e "  Password Default       : ${BOLD}P4stibis@${NC}"
echo -e "  HTTP Boot Endpoint     : ${BOLD}http://${SERVER_IP}:8080/ltsp/${NC}"
echo -e "  Port Agen Klien Lab    : ${BOLD}TCP 9898${NC}"
echo -e "  Port Monitoring Veyon  : ${BOLD}TCP 11100${NC}"
echo -e "==============================================================================\n"
