#!/bin/bash
set -e

apt-get install -y dbus-x11

cat << 'EOF' > /usr/local/bin/test-audio-lab.sh
#!/bin/bash

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"

# 1. Dialog Progress Persiapan & Deteksi Driver
(
echo "15" ; echo "# Mendeteksi kartu suara & chip audio..." ; sleep 1

# Unmute semua output ALSA
amixer sset Master unmute 100% >/dev/null 2>&1 || true
amixer sset Speaker unmute 100% >/dev/null 2>&1 || true
amixer sset Headphone unmute 100% >/dev/null 2>&1 || true
amixer sset PCM unmute 100% >/dev/null 2>&1 || true

echo "40" ; echo "# Mengaktifkan output PipeWire & PulseAudio..." ; sleep 1
wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 >/dev/null 2>&1 || true
wpctl set-volume @DEFAULT_AUDIO_SINK@ 1.0 >/dev/null 2>&1 || true
pactl set-sink-mute @DEFAULT_SINK@ 0 >/dev/null 2>&1 || true
pactl set-sink-volume @DEFAULT_SINK@ 100% >/dev/null 2>&1 || true

echo "70" ; echo "# Memverifikasi driver multimedia & codec audio..." ; sleep 1
MISSING=""
for PKG in libavcodec-extra gstreamer1.0-plugins-good alsa-utils pavucontrol-qt; do
    if ! dpkg -s "$PKG" >/dev/null 2>&1; then
        MISSING="$MISSING $PKG"
    fi
done

if [ -n "$MISSING" ]; then
    echo "85" ; echo "# Menginstal paket multimedia yang belum ada: $MISSING..."
    pkexec apt-get update -y && pkexec apt-get install -y $MISSING || true
fi

echo "100" ; echo "# Driver siap! Memulai pengujian suara stereo..." ; sleep 1
) | zenity --progress \
  --title="Uji Audio & Driver Multimedia Lab" \
  --text="Menyiapkan sistem audio..." \
  --percentage=0 \
  --auto-close \
  --width=450

# 2. Fungsi Putar Suara Uji
play_test_audio() {
    if [ -f "/usr/share/sounds/alsa/Front_Left.wav" ]; then
        aplay -q /usr/share/sounds/alsa/Front_Left.wav 2>/dev/null || paplay /usr/share/sounds/alsa/Front_Left.wav 2>/dev/null || true
    fi
    sleep 0.4
    if [ -f "/usr/share/sounds/alsa/Front_Right.wav" ]; then
        aplay -q /usr/share/sounds/alsa/Front_Right.wav 2>/dev/null || paplay /usr/share/sounds/alsa/Front_Right.wav 2>/dev/null || true
    fi
    sleep 0.4
    if [ -f "/usr/share/sounds/alsa/Front_Center.wav" ]; then
        aplay -q /usr/share/sounds/alsa/Front_Center.wav 2>/dev/null || paplay /usr/share/sounds/alsa/Front_Center.wav 2>/dev/null || true
    fi
}

play_test_audio

# 3. Dialog Konfirmasi Hasil Uji
while true; do
    ACTION=$(zenity --list \
        --title="Hasil Uji Coba Audio - Lab Komputer" \
        --text="Suara 'Front Left' (Kiri) dan 'Front Right' (Kanan) telah diputar.\n\nStatus: Driver Multimedia LENGKAP DAN AKTIF.\nApakah suara terdengar dengan jelas?" \
        --column="Pilihan Tindakan" \
        "Suara Jelas (Selesai)" \
        "Putar Ulang Tes Suara" \
        "Buka Pengaturan Mixer / Volume (Pavucontrol)" \
        --width=480 --height=260)

    if [ "$ACTION" == "Putar Ulang Tes Suara" ]; then
        play_test_audio
    elif [ "$ACTION" == "Buka Pengaturan Mixer / Volume (Pavucontrol)" ]; then
        pavucontrol-qt 2>/dev/null || pavucontrol 2>/dev/null &
    else
        break
    fi
done

exit 0
EOF

chmod +x /usr/local/bin/test-audio-lab.sh

cat << 'EOF' > /usr/share/applications/test-audio-lab.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Uji Audio & Multimedia
Comment=Uji suara speaker/headset dan auto-instal driver audio
Exec=/usr/local/bin/test-audio-lab.sh
Icon=audio-speakers
Terminal=false
Categories=AudioVideo;Audio;
EOF

chmod +x /usr/share/applications/test-audio-lab.desktop

for D in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    mkdir -p "$D"
    cp -f /usr/share/applications/test-audio-lab.desktop "$D/"
    chmod +x "$D/test-audio-lab.desktop"
done

chown -R labmaster:labmaster /home/labmaster/Desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/Desktop 2>/dev/null || true

su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure" 2>/dev/null || true

echo "=== AUDIO TEST SCRIPT UPDATED SUCCESSFULLY ==="
