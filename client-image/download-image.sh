#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - PRE-BUILT MASTER IMAGE DOWNLOADER
#  SMP Muhammadiyah 1 Jakarta
#  Downloads ready-to-use 5.6GB SquashFS LZ4 image directly from GitHub Releases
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

RELEASE_TAG="v1.0.0"
BASE_URL="https://github.com/gulbudin/musakarta-diskless-lab/releases/download/${RELEASE_TAG}"
TARGET_IMG="/srv/ltsp/images/lab-master-apps.img"
TFTP_DIR="/srv/tftp/ltsp/lab-master-apps"
WORK_DIR="/tmp/musakarta-img-download"

mkdir -p /srv/ltsp/images
mkdir -p "$TFTP_DIR"

echo -e "\n${CYAN}==============================================================================${NC}"
echo -e "${BOLD}${CYAN}  PENGUNDUH MASTER IMAGE KLIEN DISKLESS MUSAKARTA (~5.6 GB)${NC}"
echo -e "${CYAN}==============================================================================${NC}"

if [ "$1" = "--auto" ]; then
    CHOICE="1"
else
    echo -e "Silakan pilih sumber pengunduhan:"
    echo -e "  ${GREEN}[1] Unduh Otomatis dari GitHub Releases (${RELEASE_TAG}) [DIREKOMENDASIKAN]${NC}"
    echo -e "  [2] Masukkan URL Unduh Langsung (Direct HTTP/HTTPS URL)"
    echo -e "  [3] Unduh via Google Drive ID"
    echo -e "  [4] Petunjuk Salin Manual dari Flashdisk / Harddisk Eksternal"
    echo ""
    read -p "Pilihan Anda [1]: " CHOICE
    CHOICE=${CHOICE:-1}
fi

case "$CHOICE" in
  1)
    mkdir -p "$WORK_DIR"
    cd "$WORK_DIR"

    echo -e "\n${CYAN}[1/4] Mengunduh SHA256SUMS, Kernel (vmlinuz), dan Initrd...${NC}"
    wget -q --show-progress -O SHA256SUMS "${BASE_URL}/SHA256SUMS"
    wget -c --show-progress -O vmlinuz "${BASE_URL}/vmlinuz"
    wget -c --show-progress -O initrd.img "${BASE_URL}/initrd.img"

    echo -e "\n${CYAN}[2/4] Mengunduh 4 bagian Master Image SquashFS (~5.6 GB total)...${NC}"
    for PART in 00 01 02 03; do
        echo -e "  ${YELLOW}>>> Mengunduh lab-master-apps.img.part.${PART}...${NC}"
        wget -c --show-progress -O "lab-master-apps.img.part.${PART}" "${BASE_URL}/lab-master-apps.img.part.${PART}"
    done

    echo -e "\n${CYAN}[3/4] Memverifikasi Integritas File & Menggabungkan Image...${NC}"
    sha256sum -c SHA256SUMS --ignore-missing
    echo -e "  Menggabungkan part.00 - part.03 ke ${TARGET_IMG}..."
    cat lab-master-apps.img.part.00 lab-master-apps.img.part.01 lab-master-apps.img.part.02 lab-master-apps.img.part.03 > "$TARGET_IMG"

    echo -e "  Memverifikasi checksum file gabungan final..."
    EXPECTED_HASH=$(grep '  lab-master-apps.img$' SHA256SUMS | awk '{print $1}')
    ACTUAL_HASH=$(sha256sum "$TARGET_IMG" | awk '{print $1}')
    if [ -n "$EXPECTED_HASH" ] && [ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]; then
        echo -e "${RED}[ERROR] Checksum gabungan tidak cocok! Harap ulangi unduhan.${NC}"
        exit 1
    fi
    echo -e "  ${GREEN}✓ Checksum SHA256 cocok 100%!${NC}"

    echo -e "\n${CYAN}[4/4] Memasang Kernel, Initrd & Memperbarui LTSP Ramdisk...${NC}"
    cp -f vmlinuz "${TFTP_DIR}/vmlinuz"
    cp -f initrd.img "${TFTP_DIR}/initrd.img"
    chmod 644 "${TFTP_DIR}/vmlinuz" "${TFTP_DIR}/initrd.img" "$TARGET_IMG"

    cd /
    rm -rf "$WORK_DIR"
    if command -v ltsp >/dev/null 2>&1; then
        ltsp initrd
    fi

    echo -e "\n${GREEN}==============================================================================${NC}"
    echo -e "${GREEN}${BOLD}  MASTER IMAGE KLIEN BERHASIL DIUNDUH & DIPASANG! 🚀${NC}"
    echo -e "  Image  : ${BOLD}${TARGET_IMG}${NC}"
    echo -e "  Kernel : ${BOLD}${TFTP_DIR}/vmlinuz${NC}"
    echo -e "  Initrd : ${BOLD}${TFTP_DIR}/initrd.img${NC}"
    echo -e "${GREEN}==============================================================================${NC}\n"
    exit 0
    ;;
  2)
    read -p "Masukkan URL Direct Download (.img): " DIRECT_URL
    if [ -n "$DIRECT_URL" ]; then
        echo -e "\n${YELLOW}Mengunduh master image ke $TARGET_IMG...${NC}"
        wget -c --show-progress "$DIRECT_URL" -O "$TARGET_IMG"
    else
        echo -e "${RED}URL tidak boleh kosong.${NC}"
        exit 1
    fi
    ;;
  3)
    read -p "Masukkan Google Drive File ID: " GDRIVE_ID
    if [ -n "$GDRIVE_ID" ]; then
        echo -e "\n${YELLOW}Mengunduh via Google Drive...${NC}"
        wget --load-cookies /tmp/cookies.txt "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id='${GDRIVE_ID} -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1/p')&id=${GDRIVE_ID}" -O "$TARGET_IMG" && rm -rf /tmp/cookies.txt
    else
        echo -e "${RED}File ID tidak boleh kosong.${NC}"
        exit 1
    fi
    ;;
  4)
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

# Ekstrak kernel & initrd otomatis untuk opsi 2 & 3
if [ -f "$TARGET_IMG" ]; then
    echo -e "\n${BOLD}Mengekstrak Kernel & Initramfs dari Image yang Diunduh...${NC}"
    unsquashfs -d /tmp/sq-check -e boot/vmlinuz* boot/initrd.img* "$TARGET_IMG" 2>/dev/null || true

    VMLINUZ=$(ls -1t /tmp/sq-check/boot/vmlinuz-* 2>/dev/null | head -n1)
    INITRD=$(ls -1t /tmp/sq-check/boot/initrd.img-* 2>/dev/null | head -n1)

    if [ -n "$VMLINUZ" ] && [ -n "$INITRD" ]; then
        cp -f "$VMLINUZ" "${TFTP_DIR}/vmlinuz"
        cp -f "$INITRD" "${TFTP_DIR}/initrd.img"
        chmod 644 "${TFTP_DIR}/vmlinuz" "${TFTP_DIR}/initrd.img"
        echo -e "  ${GREEN}✓ Kernel & Initrd siap di ${TFTP_DIR}/${NC}"
    fi
    rm -rf /tmp/sq-check

    ltsp initrd
    echo -e "${GREEN}✓ Master image berhasil diunduh dan dipasang!${NC}"
fi
