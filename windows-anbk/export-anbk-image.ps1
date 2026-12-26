<#
.SYNOPSIS
    Converts VirtualBox Win10-ANBK-Master.vdi to a sparse RAW disk image and uploads it to Ubuntu Diskless Server (192.168.20.186).
.USAGE
    powershell -ExecutionPolicy Bypass -File .\export-anbk-image.ps1
#>
param(
    [string]$VmName = "Win10-ANBK-Master",
    [string]$OutRawPath = "C:\VMs\Win10-ANBK-Master\win10-anbk-master.raw",
    [string]$ServerIp = "192.168.20.186",
    [string]$ServerUser = "root",
    [switch]$SkipUpload
)

$ErrorActionPreference = "Stop"
$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$Pscp = "C:\Program Files\PuTTY\pscp.exe"

# Resolve active SATA disk UUID from VM (automatically flattens snapshot chain into RAW!)
$info = & $VBoxManage showvminfo $VmName --machinereadable
$diskLine = $info | Select-String '^"SATA-ImageUUID-0-0"=' | Select-Object -First 1
if (-not $diskLine) {
    throw "Disk SATA-0-0 tidak ditemukan pada VM '$VmName'"
}
$DiskUuid = ($diskLine.ToString().Split('=')[1]).Trim('"')
Write-Host "[*] Disk aktif VM '$VmName' (termasuk snapshot): $DiskUuid" -ForegroundColor Cyan

if (Test-Path $OutRawPath) {
    Write-Host "[*] Menghapus file RAW lama: $OutRawPath" -ForegroundColor Yellow
    Remove-Item -Force $OutRawPath
}

Write-Host "=== [1/2] Konversi Disk VM -> RAW ($OutRawPath) ===" -ForegroundColor Cyan
& $VBoxManage clonemedium disk $DiskUuid $OutRawPath --format RAW
$sizeGB = [math]::Round((Get-Item $OutRawPath).Length / 1GB, 2)
Write-Host "  [OK] Selesai! Ukuran RAW: $sizeGB GB" -ForegroundColor Green

if ($SkipUpload) {
    Write-Host "[INFO] -SkipUpload aktif. File siap diunggah manual ke ${ServerIp}:/srv/windows-anbk/win10-anbk-master.raw"
    exit 0
}

Write-Host "=== [2/2] Mengunggah ke Server Ubuntu ${ServerIp}:/srv/windows-anbk/ ===" -ForegroundColor Cyan
if (-not (Test-Path $Pscp)) {
    throw "pscp.exe tidak ditemukan di $Pscp"
}
Write-Host "Masukkan password root server jika diminta..."
& $Pscp $OutRawPath "${ServerUser}@${ServerIp}:/srv/windows-anbk/win10-anbk-master.raw"
Write-Host "[OK] Upload selesai! Lanjut jalankan: sudo bash /opt/musakarta-diskless-lab/windows-anbk/server-setup-iscsi.sh" -ForegroundColor Green
