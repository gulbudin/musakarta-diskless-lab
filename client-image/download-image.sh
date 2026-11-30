#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - PRE-BUILT MASTER IMAGE DOWNLOADER
#  SMP Muhammadiyah 1 Jakarta
# ==============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[ERROR] Skrip ini harus dijalankan sebagai root (gunakan sudo bash download-image.sh)${NC}"
  exit 1
fi

TARGET_IMG="/srv/ltsp/images/lab-master-apps.img"
mkdir -p /srv/ltsp/images
mkdir -p /srv/tftp/ltsp/lab-master-apps

echo -e "\n${CYAN}==============================================================================${NC}"
echo -e "${BOLD}${CYAN}  PENGUNDUH MASTER IMAGE KLIEN DISKLESS MUSAKARTA (~5.6 GB)${NC}"
echo -e "${CYAN}==============================================================================${NC}"

echo -e "Silakan pilih sumber pengunduhan:"
echo -e "  [1] Masukkan URL Unduh Langsung (Direct HTTP/HTTPS URL)"
echo -e "  [2] Unduh via Google Drive ID"
echo -e "  [3] Petunjuk Salin Manual dari Flashdisk / Harddisk Eksternal"
echo ""
read -p "Pilihan Anda [1/2/3]: " CHOICE

case "$CHOICE" in
  1)
    read -p "Masukkan URL Direct Download (.img): " DIRECT_URL
    if [ -n "$DIRECT_URL" ]; then
        echo -e "\n${YELLOW}Mengunduh master image ke $TARGET_IMG...${NC}"
        wget -c "$DIRECT_URL" -O "$TARGET_IMG"
    else
        echo -e "${RED}URL tidak boleh kosong.${NC}"
        exit 1
    fi
    ;;
  2)
    read -p "Masukkan Google Drive File ID: " GDRIVE_ID
    if [ -n "$GDRIVE_ID" ]; then
        echo -e "\n${YELLOW}Mengunduh via Google Drive...${NC}"
        wget --load-cookies /tmp/cookies.txt "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id='${GDRIVE_ID} -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1/p')&id=${GDRIVE_ID}" -O "$TARGET_IMG" && rm -rf /tmp/cookies.txt
    else
        echo -e "${RED}File ID tidak boleh kosong.${NC}"
        exit 1
    fi
    ;;
  3)
    echo -e "\n${BOLD}Petunjuk Salin Manual:${NC}"
    echo -e "1. Tancapkan flashdisk ke port USB server."
    echo -e "2. Salin file master image ke direktori berikut:"
    echo -e "   ${BOLD}${CYAN}cp /media/usb/lab-master-apps.img /srv/ltsp/images/lab-master-apps.img${NC}"
    echo -e "3. Ekstrak kernel dan initrd dari image tersebut:"
    echo -e "   ${BOLD}${CYAN}unsquashfs -d /tmp/sq-check -e boot/vmlinuz* boot/initrd.img* /srv/ltsp/images/lab-master-apps.img${NC}"
    echo -e "   ${BOLD}${CYAN}cp /tmp/sq-check/boot/vmlinuz* /srv/tftp/ltsp/lab-master-apps/vmlinuz${NC}"
    echo -e "   ${BOLD}${CYAN}cp /tmp/sq-check/boot/initrd.img* /srv/tftp/ltsp/lab-master-apps/initrd.img${NC}"
    echo -e "   ${BOLD}${CYAN}ltsp initrd && rm -rf /tmp/sq-check${NC}"
    exit 0
    ;;
  *)
    echo -e "${RED}Pilihan tidak valid.${NC}"
    exit 1
    ;;
esac

# Ekstrak kernel & initrd otomatis jika download selesai
if [ -f "$TARGET_IMG" ]; then
    echo -e "\n${BOLD}Mengekstrak Kernel & Initramfs dari Image yang Diunduh...${NC}"
    unsquashfs -d /tmp/sq-check -e boot/vmlinuz* boot/initrd.img* "$TARGET_IMG" 2>/dev/null || true
    
    VMLINUZ=$(ls -1t /tmp/sq-check/boot/vmlinuz-* 2>/dev/null | head -n1)
    INITRD=$(ls -1t /tmp/sq-check/boot/initrd.img-* 2>/dev/null | head -n1)

    if [ -n "$VMLINUZ" ] && [ -n "$INITRD" ]; then
        cp -f "$VMLINUZ" /srv/tftp/ltsp/lab-master-apps/vmlinuz
        cp -f "$INITRD" /srv/tftp/ltsp/lab-master-apps/initrd.img
        chmod 644 /srv/tftp/ltsp/lab-master-apps/vmlinuz /srv/tftp/ltsp/lab-master-apps/initrd.img
        echo -e "  ${GREEN}✓ Kernel & Initrd siap di /srv/tftp/ltsp/lab-master-apps/${NC}"
    fi
    rm -rf /tmp/sq-check

    # Update LTSP ramdisk
    ltsp initrd
    echo -e "${GREEN}✓ Master image berhasil diunduh dan dipasang!${NC}"
fi
