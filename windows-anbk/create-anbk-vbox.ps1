<#
.SYNOPSIS
    Creates a ready-to-install VirtualBox VM (Legacy BIOS / MBR, 30 GB) for Musakarta Windows 10 ANBK Diskless Master Image.
.USAGE
    powershell -ExecutionPolicy Bypass -File .\create-anbk-vbox.ps1 -IsoPath "C:\Users\server3\Downloads\Win10_LTSC_x64.iso"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$IsoPath,

    [string]$VmName = "Win10-ANBK-Master",
    [string]$VmBaseDir = "C:\VMs\Win10-ANBK-Master",
    [int]$MemoryMB = 4096,
    [int]$Cpus = 4,
    [int]$DiskSizeMB = 30720
)

$ErrorActionPreference = "Stop"
$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"

if (-not (Test-Path $VBoxManage)) {
    throw "VBoxManage.exe tidak ditemukan di $VBoxManage"
}
if (-not (Test-Path $IsoPath)) {
    throw "File ISO Windows 10 tidak ditemukan di: $IsoPath"
}

$IsoFull = (Resolve-Path $IsoPath).Path
$VdiPath = Join-Path $VmBaseDir "$VmName.vdi"

# Check if VM already exists
$existing = & $VBoxManage list vms | Select-String "`"$VmName`""
if ($existing) {
    Write-Host "[!] VM '$VmName' sudah ada. Hapus dulu di VirtualBox jika ingin membuat ulang." -ForegroundColor Yellow
    exit 1
}

New-Item -ItemType Directory -Force -Path $VmBaseDir | Out-Null

Write-Host "=== [1/4] Membuat VM '$VmName' (Legacy BIOS / MBR, Windows 10 64-bit) ===" -ForegroundColor Cyan
& $VBoxManage createvm --name $VmName --ostype "Windows10_64" --basefolder (Split-Path $VmBaseDir -Parent) --register

# IMPORTANT: Firmware MUST be BIOS (not EFI) to match lab PCs (ASRock/Gigabyte Legacy BIOS PXE)
& $VBoxManage modifyvm $VmName `
    --firmware bios `
    --memory $MemoryMB `
    --cpus $Cpus `
    --vram 128 `
    --graphicscontroller vboxsvga `
    --chipset piix3 `
    --ioapic on `
    --rtcuseutc off `
    --boot1 dvd --boot2 disk --boot3 none --boot4 none `
    --nic1 nat `
    --nictype1 82540EM `
    --audio-driver none `
    --usb on `
    --mouse usbtablet `
    --clipboard-mode bidirectional

Write-Host "=== [2/4] Membuat Disk Virtual 30 GB (Dynamic VDI) ===" -ForegroundColor Cyan
& $VBoxManage createmedium disk --filename $VdiPath --size $DiskSizeMB --format VDI --variant Standard

Write-Host "=== [3/4] Memasang Storage SATA + ISO Windows 10 ===" -ForegroundColor Cyan
& $VBoxManage storagectl $VmName --name "SATA" --add sata --controller IntelAhci --portcount 2 --bootable on
& $VBoxManage storageattach $VmName --storagectl "SATA" --port 0 --device 0 --type hdd --medium $VdiPath
& $VBoxManage storageattach $VmName --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $IsoFull

# Share current windows-anbk folder into VM so prepare-anbk-iscsi.ps1 is easy to copy (optional, no Guest Additions needed if copied via HTTP)
Write-Host "=== [4/4] Menyalakan VM '$VmName' ===" -ForegroundColor Green
& $VBoxManage startvm $VmName --type gui

Write-Host ""
Write-Host "[OK] VM '$VmName' sudah menyala!" -ForegroundColor Green
Write-Host "Langkah di dalam jendela VirtualBox:"
Write-Host "  1. Instal Windows 10 64-bit seperti biasa (buat user lokal: Siswa, password kosong)."
Write-Host "  2. JANGAN pasang VirtualBox Guest Additions."
Write-Host "  3. Pasang Exambrowser Client ANBK ke C:\ANBK\ dan Veyon Service (kunci musakarta)."
Write-Host "  4. Salin driver LAN Realtek RTL8111/8168 (untuk ASRock & Gigabyte) ke C:\Drivers\."
Write-Host "  5. Jalankan prepare-anbk-iscsi.ps1 sebagai Administrator -> Shutdown VM."
Write-Host "  6. Jalankan .\export-anbk-image.ps1 untuk konversi ke .raw & unggah ke server 192.168.20.186."
