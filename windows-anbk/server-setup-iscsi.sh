#!/usr/bin/env bash
# ==============================================================================
#  MUSAKARTA DISKLESS LAB - WINDOWS 10 ANBK iSCSI SERVER SETUP (DUAL-BOOT READY)
#  Runs on Ubuntu Server (192.168.20.186) alongside existing Linux LTSP.
#  - Port 3260 (LIO iSCSI via targetcli-fb) — ZERO conflict with Linux LTSP!
#  - Uses loopback + device-mapper copy-on-write (dm-snapshot) ephemeral overlays
#    so every client PC boots cleanly and resets automatically on reboot!
# ==============================================================================

set -e

SERVER_IP="${ANBK_SERVER_IP:-}"
if [ -z "$SERVER_IP" ]; then
    if ip -4 addr show | grep -q "192\.168\.20\.186/"; then
        SERVER_IP="192.168.20.186"
    else
        SERVER_IP=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' | head -n1)
    fi
fi
[ -z "$SERVER_IP" ] && SERVER_IP="192.168.20.186"

WIN_DIR="/srv/windows-anbk"
MASTER_IMG="${WIN_DIR}/win10-anbk-master.raw"
SNAP_DIR="${WIN_DIR}/snapshots"
BOOT_MODE_FILE="/etc/ltsp/boot-mode"
IQN_PREFIX="iqn.2026-12.id.sch.smpmusakarta"

mkdir -p "$WIN_DIR" "$SNAP_DIR"

echo "=== [1/4] Memasang paket targetcli-fb & dmsetup (LIO iSCSI Engine) ==="
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq targetcli-fb dmsetup

systemctl enable rtslib-fb-targetctl.service 2>/dev/null || true

echo "=== [2/4] Membuat skrip pengelola Ephemeral Snapshot per Klien (/usr/local/bin/musakarta-anbk-iscsi) ==="
cat << 'EOF' > /usr/local/bin/musakarta-anbk-iscsi
#!/usr/bin/env bash
# Manage Windows 10 ANBK iSCSI targets (ephemeral dm-snapshot per client slot)
# Usage:
#   musakarta-anbk-iscsi provision <count>   # Create N clean ephemeral targets (default 30)
#   musakarta-anbk-iscsi reset-all           # Wipe all writebacks and recreate clean targets
#   musakarta-anbk-iscsi reset <slot>        # Wipe single slot (e.g., 01..30)
#   musakarta-anbk-iscsi status              # Show active iSCSI targets & snapshot usage
set -e

WIN_DIR="/srv/windows-anbk"
MASTER_IMG="${WIN_DIR}/win10-anbk-master.raw"
SNAP_DIR="${WIN_DIR}/snapshots"
IQN_PREFIX="iqn.2026-12.id.sch.smpmusakarta"
SNAP_SIZE_MB=4096

ensure_master_loop() {
    if [ -b "$MASTER_IMG" ]; then
        MASTER_LOOP=$(readlink -f "$MASTER_IMG")
        blockdev --setro "$MASTER_LOOP" 2>/dev/null || true
    elif [ -f "$MASTER_IMG" ]; then
        MASTER_LOOP=$(losetup -j "$MASTER_IMG" | awk -F: '{print $1; exit}')
        if [ -z "$MASTER_LOOP" ]; then
            MASTER_LOOP=$(losetup -f --show -r "$MASTER_IMG")
        fi
    else
        echo "ERROR: Master image tidak ditemukan di $MASTER_IMG"
        exit 1
    fi
    MASTER_SECTORS=$(blockdev --getsz "$MASTER_LOOP")
}

create_slot() {
    local idx=$(printf "%02d" "$1")
    local dm_name="anbk-pc-${idx}"
    local snap_file="${SNAP_DIR}/pc-${idx}.cow"
    local iqn="${IQN_PREFIX}:anbk-pc-${idx}"

    # Tear down existing target/dm if present
    targetcli /iscsi delete "$iqn" >/dev/null 2>&1 || true
    targetcli /backstores/block delete "$dm_name" >/dev/null 2>&1 || true
    dmsetup remove -f "$dm_name" >/dev/null 2>&1 || true

    local old_loop
    old_loop=$(losetup -j "$snap_file" | awk -F: '{print $1; exit}')
    [ -n "$old_loop" ] && losetup -d "$old_loop" 2>/dev/null || true

    rm -f "$snap_file"
    truncate -s "${SNAP_SIZE_MB}M" "$snap_file"
    local cow_loop
    cow_loop=$(losetup -f --show "$snap_file")

    # Create ephemeral Copy-on-Write block device (Origin=Master RO, COW=sparse 4GB file)
    echo "0 ${MASTER_SECTORS} snapshot ${MASTER_LOOP} ${cow_loop} P 8" | dmsetup create "$dm_name"

    # Expose via LIO iSCSI (open ACL for lab subnet, no CHAP needed in isolated LAN)
    targetcli /backstores/block create name="$dm_name" dev="/dev/mapper/${dm_name}" >/dev/null
    targetcli /iscsi create "$iqn" >/dev/null
    targetcli "/iscsi/${iqn}/tpg1/luns" create "/backstores/block/${dm_name}" >/dev/null
    targetcli "/iscsi/${iqn}/tpg1" set attribute authentication=0 demo_mode_write_protect=0 generate_node_acls=1 cache_dynamic_acls=1 >/dev/null
    targetcli "/iscsi/${iqn}/tpg1" set parameter ImmediateData=No InitialR2T=Yes MaxRecvDataSegmentLength=65536 MaxXmitDataSegmentLength=65536 FirstBurstLength=65536 MaxBurstLength=65536 >/dev/null
}

case "${1:-status}" in
    provision|reset-all)
        COUNT="${2:-30}"
        mkdir -p "$SNAP_DIR"
        ensure_master_loop
        echo "Menyiapkan ${COUNT} slot iSCSI Ephemeral Windows 10 ANBK (Master: $MASTER_IMG)..."
        for i in $(seq 1 "$COUNT"); do
            create_slot "$i"
            printf "  [OK] Slot %02d -> %s:anbk-pc-%02d\n" "$i" "$IQN_PREFIX" "$i"
        done
        targetcli saveconfig >/dev/null 2>&1 || true
        echo "Selesai! ${COUNT} target iSCSI siap untuk boot ANBK."
        ;;
    reset)
        SLOT="${2:?Masukkan nomor slot (misal: 01)}"
        ensure_master_loop
        create_slot "$SLOT"
        echo "[OK] Slot $SLOT di-reset bersih."
        ;;
    status)
        echo "=== MASTER IMAGE ==="
        ls -lh "$MASTER_IMG" 2>/dev/null || echo "(Belum ada $MASTER_IMG)"
        echo "=== ACTIVE DM SNAPSHOTS ==="
        dmsetup status | grep "^anbk-pc-" || echo "(Belum ada snapshot aktif)"
        echo "=== SNAPSHOT DISK USAGE ==="
        du -sh "$SNAP_DIR" 2>/dev/null || true
        ;;
    *)
        echo "Usage: $0 {provision [N]|reset-all [N]|reset <slot>|status}"
        exit 1
        ;;
esac
EOF
chmod 755 /usr/local/bin/musakarta-anbk-iscsi

echo "=== [3/4] Membuat skrip saklar Mode Boot Dual-Boot (/usr/local/bin/musakarta-boot-mode) ==="
cat << EOF > /usr/local/bin/musakarta-boot-mode
#!/usr/bin/env bash
# Switch lab PXE boot mode between Linux LTSP (default) and Windows 10 ANBK (iSCSI)
# Usage: musakarta-boot-mode {linux|windows-anbk|menu|status}
set -e

SERVER_IP="${SERVER_IP}"
IQN_PREFIX="${IQN_PREFIX}"
BOOT_MODE_FILE="${BOOT_MODE_FILE}"
MODE="\${1:-status}"

write_linux_ipxe() {
    cat << 'IPXE' > /srv/tftp/ltsp/ltsp.ipxe
#!ipxe
# LTSP iPXE - Mode: LINUX DISKLESS (SMP Muhammadiyah 1 Jakarta)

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
IPXE
    sed -i "s|\${SERVER_IP}|${SERVER_IP}|g" /srv/tftp/ltsp/ltsp.ipxe
    echo "linux" > "\$BOOT_MODE_FILE"
    echo "[OK] Mode Boot Lab: LINUX DISKLESS (Default Harian)"
}

write_windows_anbk_ipxe() {
    cat << 'IPXE' > /srv/tftp/ltsp/ltsp.ipxe
#!ipxe
# Musakarta iPXE - Mode: WINDOWS 10 ANBK DISKLESS (Per-MAC iSCSI SAN Boot)

set keep-san 1
chain http://${SERVER_IP}:8090/anbk/slot.ipxe?mac=\${mac:hexhyp}&ip=\${ip} || goto fallback_slot

:fallback_slot
echo Memuat Windows 10 ANBK via iSCSI (${SERVER_IP})...
sanboot iscsi:${SERVER_IP}:::0:${IQN_PREFIX}:anbk-pc-01 || goto retry_win

:retry_win
echo Gagal menyambung iSCSI Windows ANBK, mencoba ulang dalam 3 detik...
sleep 3
goto fallback_slot
IPXE
    sed -i "s|\${SERVER_IP}|${SERVER_IP}|g; s|\${IQN_PREFIX}|${IQN_PREFIX}|g" /srv/tftp/ltsp/ltsp.ipxe
    echo "windows-anbk" > "\$BOOT_MODE_FILE"
    echo "[OK] Mode Boot Lab: WINDOWS 10 ANBK (iSCSI)"
}

case "\$MODE" in
    linux)
        write_linux_ipxe
        ;;
    windows-anbk)
        write_windows_anbk_ipxe
        ;;
    status)
        echo "Current boot mode: \$(cat "\$BOOT_MODE_FILE" 2>/dev/null || echo linux)"
        ;;
    *)
        echo "Usage: \$0 {linux|windows-anbk|status}"
        exit 1
        ;;
esac
EOF
chmod 755 /usr/local/bin/musakarta-boot-mode

echo "=== [4/4] Menyiapkan direktori upload ANBK, izin sudoers Panel Admin, & limit upload 256MB ==="
mkdir -p /srv/tftp/anbk
chown -R www-data:www-data /srv/tftp/anbk
chmod 755 /srv/tftp/anbk

cat << 'SUDOEOF' > /etc/sudoers.d/lab-panel-anbk
www-data ALL=(root) NOPASSWD: /usr/local/bin/musakarta-boot-mode, /usr/local/bin/musakarta-anbk-iscsi
SUDOEOF
chmod 0440 /etc/sudoers.d/lab-panel-anbk
visudo -cf /etc/sudoers.d/lab-panel-anbk

# Ensure Nginx :8090 & PHP-FPM accept up to 256MB Exambrowser ANBK .zip uploads
if [ -f /etc/nginx/sites-available/lab-panel ] && ! grep -q "client_max_body_size" /etc/nginx/sites-available/lab-panel; then
    sed -i '/server_name _;/a \    client_max_body_size 256M;' /etc/nginx/sites-available/lab-panel
    nginx -t && systemctl reload nginx
fi
for ini in /etc/php/*/fpm/conf.d; do
    if [ -d "$ini" ]; then
        printf "upload_max_filesize = 256M\npost_max_size = 264M\n" > "${ini}/99-musakarta-anbk.ini"
    fi
done
systemctl reload php8.3-fpm 2>/dev/null || true

echo "linux" > "$BOOT_MODE_FILE"
echo "[OK] Pondasi iSCSI Windows ANBK terpasang (Default boot tetap: LINUX LTSP)."
echo "Setelah win10-anbk-master.raw diunggah ke ${MASTER_IMG}, jalankan:"
echo "  sudo musakarta-anbk-iscsi provision 30"
echo "  sudo musakarta-boot-mode windows-anbk   # atau lewat Panel Admin :8090 -> Konfigurasi CBT & ANBK"
echo "  sudo musakarta-boot-mode linux          # untuk kembali ke mode Linux harian"
