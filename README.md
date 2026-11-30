# 🏫 Musakarta Diskless Lab System
> **Sistem Laboratorium Komputer Diskless Modern Berbasis LTSP, iPXE Silent Boot, dan Panel Kontrol Native Filament v5**  
> Didevelop dan Digunakan Resmi di **Laboratorium Komputer SMP Muhammadiyah 1 Jakarta**

[![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04%20LTS-E95420?logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![LTSP](https://img.shields.io/badge/LTSP-24.04-0078D7?logo=linux&logoColor=white)](https://ltsp.org/)
[![Filament](https://img.shields.io/badge/Filament-v5.x-F59E0B?logo=laravel&logoColor=white)](https://filamentphp.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 🌟 Gambaran Umum (*Overview*)

**Musakarta Diskless Lab System** adalah solusi lengkap untuk mengelola puluhan komputer laboratorium sekolah **tanpa harddisk (*diskless*)**. Seluruh PC klien melakukan proses booting langsung melalui jaringan kabel LAN (*PXE/iPXE*) mengambil sistem operasi dari satu server fisik utama. 

Dengan sistem ini:
1. **Bebas Maintenance Storage Siswa**: Tidak ada harddisk di PC siswa yang rusak karena korsleting, virus, atau terhapus sembarangan. Setiap kali PC di-restart, sistem kembali bersih (*fresh state*).
2. **Instant & Silent Boot**: Bebas tampilan teks hitam/biru yang membingungkan siswa. Komputer langsung menampilkan logo & wallpaper resmi sekolah dalam hitungan detik.
3. **Panel Kontrol Pengawas Berbasis Web**: Pengawas lab / guru dapat memantau seluruh layar siswa secara *live*, mengunci layar massal, menyalakan PC serentak (*Wake-on-LAN*), dan meluncurkan portal ujian (*ExamBrowser MyCBT / SPMB / ANBK*) dari browser.

---

## 🛠️ Fitur Unggulan

### 1. Panel Web Admin Modern (Filament v5 & Laravel 12)
* **Dashboard Monitoring Real-time**: Menampilkan status online/offline tiap PC, screenshot live layar siswa tiap 10 detik, dan beban server.
* **Kontrol Massal (*Mass Control*)**:
  * ⚡ **Nyalakan Semua PC (WOL)**: Menghidupkan puluhan PC siswa secara serentak via paket Wake-on-LAN.
  * 🔒 **Kunci Semua Layar (*Screen Lock*)**: Membekukan input mouse/keyboard seluruh siswa dan menampilkan pesan instruksi pengawas berlatar biru tua elegan dengan logo sekolah.
  * 🔓 **Buka Kunci Semua (*Unlock Screen*)**: Mengembalikan layar siswa seketika ke desktop normal.
  * 🎓 **Luncurkan MyCBT & SPMB**: Membuka aplikasi ExamBrowser aman di seluruh PC secara bersamaan.
  * 🛑 **Tutup ExamBro & Matikan Semua PC**: Menutup aplikasi ujian atau mematikan seluruh PC lab hanya dengan satu klik.
* **Integrasi Veyon Classroom**: Sinkronisasi otomatis daftar komputer lab, unduh *Teacher Public Key*, dan kontrol remote view.

### 2. Client OS Master Image (LXQt + School Creative Suite)
* **Desktop Ringan & Cepat**: Menggunakan LXQt Desktop yang responsif bahkan pada komputer spesifikasi rendah (RAM 2 GB, Dual Core).
* **Paket Aplikasi Belajar Lengkap**:
  * **Ujian / Asesmen**: ExamBrowser SPMB, ExamBrowser MyCBT, Siap ANBK Pusmendik.
  * **Coding & Game Dev**: Scratch 3 (TurboWarp Desktop), Godot Engine 4.3, Geany IDE.
  * **Multimedia & Grafis**: Blender 3D, GIMP Image Editor, Inkscape Vector, VLC Media Player.
  * **Perkantoran**: LibreOffice Writer, Calc, Impress.
  * **Browser**: Google Chrome Native dengan Enterprise Policy (terkunci ke portal sekolah).

---

## 🏗️ Topologi & Arsitektur Jaringan

```mermaid
flowchart TD
    subgraph Server_Utama ["Server Fisik Diskless (11.11.11.188)"]
        NFS["NFS Server (/srv/ltsp)"]
        TFTP["TFTP & Proxy DHCP (dnsmasq)"]
        HTTP_BOOT["HTTP Boot Engine (:8080)"]
        PANEL["Panel Admin Filament (:8090)"]
        IMAGE["SquashFS LZ4 Image (lab-master-apps.img)"]
    end

    SWITCH["Gigabit Switch Lab (Unmanaged / Managed)"]
    
    subgraph Client_Lab ["Komputer Klien Lab (Tanpa Harddisk)"]
        PC1["PC Klien 01 (11.11.11.191)"]
        PC2["PC Klien 02 (11.11.11.192)"]
        PC3["PC Klien 03 (11.11.11.193)"]
        PCN["PC Klien 30..."]
    end

    Server_Utama -->|Kabel LAN Cat6| SWITCH
    SWITCH --> PC1
    SWITCH --> PC2
    SWITCH --> PC3
    SWITCH --> PCN

    PC3 -.->|Status & Screenshot (Port 9898)| PANEL
    PANEL -.->|Lock / Unlock / WOL| PC3
```

---

## 🚀 Panduan Instalasi di Server Baru (*Install from Scratch*)

Cukup sediakan server fisik atau mesin virtual dengan **Ubuntu 24.04 LTS atau 22.04 LTS (Fresh Install)**, lalu jalankan perintah berikut sebagai `root`:

### Langkah 1: Kloning Repositori
```bash
git clone https://github.com/gulbudin/musakarta-diskless-lab.git /opt/musakarta-diskless-lab
cd /opt/musakarta-diskless-lab
chmod +x install.sh
```

### Langkah 2: Jalankan Skrip Instalasi
```bash
./install.sh
```
Skrip installer akan secara otomatis:
1. Mendeteksi interface jaringan dan alamat IP server Anda.
2. Memasang paket dependensi (`ltsp`, `dnsmasq`, `nfs-kernel-server`, `nginx`, `php8.3-fpm`, `squashfs-tools`, dsb.).
3. Menata konfigurasi Proxy DHCP, TFTP, NFS exports, dan iPXE silent boot.
4. Memasang Web Admin Panel Filament v5 di port `8090` lengkap dengan database SQLite awal.
5. Membangun ramdisk jaringan `ltsp.img`.

---

## 💿 Menyiapkan Master Image Klien

Setelah server terpasang, Anda membutuhkan file image OS klien (`/srv/ltsp/images/lab-master-apps.img`). Anda dapat memilih **salah satu dari 2 cara**:

### Pilihan A: Unduh Image Siap Pakai langsung dari GitHub Releases (Direkomendasikan ⭐)
Image OS klien lengkap (~5.6 GB, Ubuntu 24.04 LXQt + ExamBrowser + Scratch 3 + Godot + Blender + LibreOffice + Lock Screen) sudah dilampirkan langsung di halaman **[GitHub Releases v1.0.0](https://github.com/gulbudin/musakarta-diskless-lab/releases/tag/v1.0.0)**.

Cukup jalankan perintah ini di server (otomatis mengunduh 4 part, menggabungkan, memverifikasi SHA256, dan memasang kernel & initrd):
```bash
cd /opt/musakarta-diskless-lab
sudo bash client-image/download-image.sh --auto
```

### Pilihan B: Bangun Image dari Nol (*Build from Scratch*)
Jika Anda ingin membangun sistem operasi klien sendiri dari nol:
```bash
cd /opt/musakarta-diskless-lab
sudo bash client-image/build-client-image.sh
```
Skrip ini akan mengunduh sistem dasar Ubuntu 24.04 via `debootstrap`, menginstal lingkungan desktop LXQt, paket software belajar (Chrome, Scratch, Blender, LibreOffice, GIMP, VLC, lockscreen), dan mengompresinya secara otomatis ke format **SquashFS LZ4**.

---

## 🖥️ Mengakses Panel Admin Pengawas

Setelah instalasi selesai, buka browser dari laptop guru/pengawas yang terhubung di jaringan lab:

* **URL Panel Admin**: `http://11.11.11.188:8090/admin` *(sesuaikan dengan IP server Anda)*
* **Email Akun**: `admin@musakarta.sch.id`
* **Password Default**: `P4stibis@`

---

## 🔄 Pembaruan & Pemeliharaan (*Maintenance*)

Untuk memperbarui panel dan skrip agen di kemudian hari tanpa perlu install ulang, cukup jalankan:
```bash
cd /opt/musakarta-diskless-lab
sudo bash scripts/update-panel.sh
```

---

## 📜 Lisensi & Atribusi
Sistem ini dirilis di bawah lisensi **MIT License**.  
Dikembangkan untuk memajukan digitalisasi pendidikan di **SMP Muhammadiyah 1 Jakarta**.
