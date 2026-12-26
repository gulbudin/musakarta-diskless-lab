# Musakarta Windows 10 ANBK Diskless Kit (Dual-Boot + iSCSI)

Paket skrip untuk merakit **Master Image Windows 10 64-bit khusus ANBK** di VirtualBox (`11.11.11.68`) dan menjalankannya secara **Diskless iSCSI (ephemeral auto-reset)** di server Ubuntu `192.168.20.186` berdampingan dengan Linux LTSP.

## Urutan Pembuatan
1. **Siapkan ISO resmi Microsoft** Windows 10 64-bit (Enterprise LTSC 2021 atau Pro/Education 22H2).
2. **Buat VM VirtualBox (Legacy BIOS / MBR, 30 GB)** di komputer `11.11.11.68`:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\create-anbk-vbox.ps1 -IsoPath "C:\Users\server3\Downloads\Win10_x64.iso"
   ```
3. **Di dalam VM Windows 10:**
   - Instal Windows 10 dengan user lokal `Siswa` (tanpa password). **Jangan** instal VirtualBox Guest Additions.
   - Pasang **Exambrowser Client ANBK** ke `C:\ANBK\` dan **Veyon Service** (kunci publik `musakarta`).
   - Ekstrak driver LAN **Realtek RTL8111/8168** (untuk ASRock & Gigabyte) + Intel HD Graphics ke `C:\Drivers\`.
   - Klik kanan **PowerShell (Run as Administrator)** lalu jalankan:
     ```powershell
     Set-ExecutionPolicy Bypass -Scope Process -Force
     .\prepare-anbk-iscsi.ps1
     shutdown /s /t 0
     ```
4. **Konversi `.vdi` → `.raw` & unggah ke server Ubuntu (`192.168.20.186`):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\export-anbk-image.ps1
   ```
5. **Di server Ubuntu `192.168.20.186`:**
   ```bash
   sudo bash /opt/musakarta-diskless-lab/windows-anbk/server-setup-iscsi.sh
   sudo musakarta-anbk-iscsi provision 30
   sudo musakarta-boot-mode windows-anbk   # Pindah ke Mode Windows ANBK
   sudo musakarta-boot-mode linux          # Kembali ke Mode Linux Harian
   ```
