#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - RESCUE ISO BUILDER (BIOS + UEFI + VENTOY READY)
#  Builds:
#    1. musakarta-ipxe-boot.iso (~15 MB) - Network boot rescue for USB-to-LAN / non-PXE BIOS
#    2. musakarta-lab-live.iso  (~5.7 GB) - Full Offline Live USB rescue (ISO9660 Level 3)
# ==============================================================================

set -e

SERVER_IP=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' | head -n1)
[ -z "$SERVER_IP" ] && SERVER_IP="192.168.20.186"

OUT_DIR="/srv/tftp/iso"
IMG_SRC="/srv/ltsp/images/lab-master-apps.img"
VMLINUZ="/srv/tftp/ltsp/lab-master-apps/vmlinuz"
INITRD="/srv/tftp/ltsp/lab-master-apps/initrd.img"
LTSP_IMG="/srv/tftp/ltsp/ltsp.img"

mkdir -p "$OUT_DIR"

echo "=== [1/2] Building musakarta-ipxe-boot.iso (BIOS + UEFI Network Boot Rescue) ==="
WORK_IPXE="/tmp/iso-ipxe-work"
rm -rf "$WORK_IPXE"
mkdir -p "$WORK_IPXE/boot/grub"

cat << EOF > "$WORK_IPXE/boot/boot.ipxe"
#!ipxe
echo ====================================================
echo   MUSAKARTA DISKLESS LAB - NETWORK BOOT RESCUE
echo   Server: ${SERVER_IP}
echo ====================================================
:retry_dhcp
dhcp || goto retry_dhcp
chain http://${SERVER_IP}:8080/ltsp/ltsp.ipxe || shell
EOF

cp -f /boot/ipxe.lkrn "$WORK_IPXE/boot/ipxe.lkrn"
cp -f /boot/ipxe.efi "$WORK_IPXE/boot/ipxe.efi"

cat << EOF > "$WORK_IPXE/boot/grub/grub.cfg"
set timeout=3
set default=0

menuentry "Musakarta Diskless Lab - Network Boot (${SERVER_IP})" {
    if [ "\$grub_platform" = "efi" ]; then
        echo "Loading iPXE UEFI..."
        chainloader /boot/ipxe.efi
    else
        echo "Loading iPXE BIOS -> http://${SERVER_IP}:8080/ltsp/ltsp.ipxe..."
        linux16 /boot/ipxe.lkrn
        initrd16 /boot/boot.ipxe
    fi
}
EOF

grub-mkrescue -o "${OUT_DIR}/musakarta-ipxe-boot.iso" "$WORK_IPXE" -V "MUSAKARTA_IPXE" 2>&1 | tail -n 5
if [ ! -f "${OUT_DIR}/musakarta-ipxe-boot.iso" ]; then
    echo "ERROR: Failed to build musakarta-ipxe-boot.iso"
    exit 1
fi
rm -rf "$WORK_IPXE"
echo "  [OK] ${OUT_DIR}/musakarta-ipxe-boot.iso ($(du -h "${OUT_DIR}/musakarta-ipxe-boot.iso" | awk '{print $1}'))"

echo "=== [2/2] Building musakarta-lab-live.iso (BIOS + UEFI Offline Live USB, ~5.7 GB) ==="
if [ ! -f "$IMG_SRC" ] || [ ! -f "$VMLINUZ" ] || [ ! -f "$INITRD" ] || [ ! -f "$LTSP_IMG" ]; then
    echo "ERROR: Required image/kernel/initrd files missing!"
    exit 1
fi

WORK_LIVE="/tmp/iso-live-work"
rm -rf "$WORK_LIVE"
mkdir -p "$WORK_LIVE/boot/grub" "$WORK_LIVE/images"

cp -f "$VMLINUZ" "$WORK_LIVE/boot/vmlinuz"
cp -f "$INITRD" "$WORK_LIVE/boot/initrd.img"
cp -f "$LTSP_IMG" "$WORK_LIVE/boot/ltsp.img"
cp -f /boot/ipxe.lkrn "$WORK_LIVE/boot/ipxe.lkrn"
cp -f /boot/ipxe.efi "$WORK_LIVE/boot/ipxe.efi"

cat << EOF > "$WORK_LIVE/boot/boot.ipxe"
#!ipxe
dhcp && chain http://${SERVER_IP}:8080/ltsp/ltsp.ipxe || shell
EOF

# Hardlink or symlink-copy lab-master-apps.img into workdir (fast, zero extra disk copy if same fs!)
ln "$IMG_SRC" "$WORK_LIVE/images/lab-master-apps.img" 2>/dev/null || cp -f "$IMG_SRC" "$WORK_LIVE/images/lab-master-apps.img"

cat << EOF > "$WORK_LIVE/boot/grub/grub.cfg"
set timeout=4
set default=0

menuentry "Musakarta Lab Komputer - Live USB Offline (Standard)" {
    echo "Memuat Sistem Operasi Lab Musakarta (Offline Live Mode)..."
    linux /boot/vmlinuz root=LABEL=MUSAKARTA_LIVE ro rootdelay=3 ltsp.image=images/lab-master-apps.img loop.max_part=9
    initrd /boot/ltsp.img /boot/initrd.img
}

menuentry "Musakarta Lab Komputer - Salin ke RAM (Butuh RAM >= 8 GB, USB Bisa Dicabut)" {
    echo "Menyalin Image ke RAM..."
    linux /boot/vmlinuz root=LABEL=MUSAKARTA_LIVE ro rootdelay=3 ltsp.image=images/lab-master-apps.img ltsp.image_to_ram=1 loop.max_part=9
    initrd /boot/ltsp.img /boot/initrd.img
}

menuentry "Musakarta Lab Komputer - Network Boot via Server (${SERVER_IP})" {
    if [ "\$grub_platform" = "efi" ]; then
        chainloader /boot/ipxe.efi
    else
        linux16 /boot/ipxe.lkrn
        initrd16 /boot/boot.ipxe
    fi
}
EOF

# Build hybrid BIOS+UEFI ISO with ISO9660 Level 3 (supports >4GB single file)
grub-mkrescue -o "${OUT_DIR}/musakarta-lab-live.iso" "$WORK_LIVE" -iso-level 3 -V "MUSAKARTA_LIVE" 2>&1 | tail -n 5
if [ ! -f "${OUT_DIR}/musakarta-lab-live.iso" ]; then
    echo "ERROR: Failed to build musakarta-lab-live.iso"
    exit 1
fi
rm -rf "$WORK_LIVE"

# Generate SHA256SUMS for download verification
cd "$OUT_DIR"
sha256sum musakarta-ipxe-boot.iso musakarta-lab-live.iso > SHA256SUMS
chmod 644 "${OUT_DIR}/"*

echo "=== RESCUE ISOS READY AT http://${SERVER_IP}:8080/iso/ ==="
ls -lh "$OUT_DIR"
