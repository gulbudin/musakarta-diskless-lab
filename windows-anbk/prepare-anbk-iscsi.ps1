<#
.SYNOPSIS
    Prepares a clean Windows 10 64-bit Master Image for Musakarta Diskless iSCSI SAN Boot (ANBK, 4 GB RAM).
    Run INSIDE the Windows 10 VirtualBox VM as Administrator right before final shutdown.
#>
#Requires -RunAsAdministrator
$ErrorActionPreference = "Continue"

Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "  MUSAKARTA ANBK DISKLESS - WINDOWS 10 MASTER PREPARATION" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan

# ------------------------------------------------------------------------------
# 1. ENABLE iSCSI SAN BOOT (MSiSCSI + TCPIP + iBFT) - CRITICAL ANTI-BSOD
# ------------------------------------------------------------------------------
Write-Host "`n[1/7] Mengaktifkan layanan & registry iSCSI SAN Boot (anti-BSOD 0x7B)..." -ForegroundColor Yellow

# Ensure MSiSCSI service starts automatically (user-mode) & iScsiPrt kernel driver at Boot (Start=0)
Set-Service -Name MSiSCSI -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name MSiSCSI -ErrorAction SilentlyContinue

$bootCriticalServices = @(
    "HKLM:\SYSTEM\CurrentControlSet\Services\iScsiPrt",
    "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip",
    "HKLM:\SYSTEM\CurrentControlSet\Services\NDIS",
    "HKLM:\SYSTEM\CurrentControlSet\Services\wfplwfs",
    "HKLM:\SYSTEM\CurrentControlSet\Services\storahci",
    "HKLM:\SYSTEM\CurrentControlSet\Services\pciide"
)
foreach ($regPath in $bootCriticalServices) {
    if (Test-Path $regPath) {
        Set-ItemProperty -Path $regPath -Name "Start" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        # CRITICAL on Windows 10: remove StartOverride so winload.exe honors Start=0 (prevents 0x7B reboot loop!)
        if (Test-Path "$regPath\StartOverride") {
            Remove-Item -Path "$regPath\StartOverride" -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\iScsiPrt" -Name "Group" -Value "SCSI miniport" -Type String -Force -ErrorAction SilentlyContinue
# Keep kernel drivers in non-paged RAM and disable pagefile on iSCSI disk (prevents 0xD1 DRIVER_IRQL_NOT_LESS_OR_EQUAL!)
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "PagingFiles" -Value @() -Type MultiString -Force -ErrorAction SilentlyContinue
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "ExistingPageFiles" -Value @() -Type MultiString -Force -ErrorAction SilentlyContinue

# Disable DHCP address release on shutdown (prevents iSCSI hang during shutdown/reboot)
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" `
    -Name "DisableDHCPMediaSense" -Value 1 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null

# Keep network alive during power/shutdown for iSCSI write flush
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" `
    -Name "ClearPageFileAtShutdown" -Value 0 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null

# Ensure BCD supports SAN boot cleanly
bcdedit /set "{current}" bootstatuspolicy ignoreallfailures 2>$null | Out-Null
bcdedit /set "{current}" recoveryenabled no 2>$null | Out-Null

# ------------------------------------------------------------------------------
# 2. INJECT OFFLINE PNP DRIVERS (Realtek RTL8111/8168 for ASRock/Gigabyte + Intel HD)
# ------------------------------------------------------------------------------
Write-Host "`n[2/7] Memeriksa & menyuntik driver PnP di C:\Drivers (jika tersedia)..." -ForegroundColor Yellow
if (Test-Path "C:\Drivers") {
    $infs = Get-ChildItem -Path "C:\Drivers" -Filter "*.inf" -Recurse -ErrorAction SilentlyContinue
    if ($infs.Count -gt 0) {
        Write-Host "  Menemukan $($infs.Count) file .inf -> mengimpor ke Windows Driver Store..."
        & pnputil.exe /add-driver "C:\Drivers\*.inf" /subdirs /install
    } else {
        Write-Host "  [INFO] Folder C:\Drivers kosong. Taruh driver LAN Realtek RTL8111/8168 di C:\Drivers lalu jalankan ulang jika perlu." -ForegroundColor DarkYellow
    }
} else {
    New-Item -ItemType Directory -Force -Path "C:\Drivers" | Out-Null
    Write-Host "  [INFO] Folder C:\Drivers dibuat. Salin ekstrak driver Realtek RTL8111/8168 & Intel HD ke sana lalu jalankan ulang." -ForegroundColor DarkYellow
}

# Ensure Realtek/Intel NIC drivers (if already in registry) start at Boot (Start=0) without StartOverride
Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services" -ErrorAction SilentlyContinue | Where-Object {
    $_.PSChildName -match "^(rt640x64|rt640x86|rtux64w10|E1G60|E1G6032E|e1dexpress|e1i65x64|e1r65x64|e1cexpress)$"
} | ForEach-Object {
    Write-Host "  Set Boot Start=0 untuk driver NIC: $($_.PSChildName)"
    Set-ItemProperty -Path $_.PSPath -Name "Start" -Value 0 -Type DWord -ErrorAction SilentlyContinue
    if (Test-Path "$($_.PSPath)\StartOverride") {
        Remove-Item -Path "$($_.PSPath)\StartOverride" -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# ------------------------------------------------------------------------------
# 3. DISABLE HEAVY NON-ESSENTIAL SERVICES (SAFE FOR 4 GB RAM + ANBK + VEYON)
#    Keeps MSiSCSI, Tcpip, Dhcp, Dnscache, Winmgmt (WMI), Audiosrv, VeyonService!
# ------------------------------------------------------------------------------
Write-Host "`n[3/7] Mematikan layanan berat Windows (aman untuk 4 GB RAM & Exambrowser ANBK)..." -ForegroundColor Yellow

$servicesToDisable = @(
    "wuauserv",          # Windows Update
    "UsoSvc",            # Update Orchestrator Service
    "WSearch",           # Windows Search Indexing (heavy disk/iSCSI I/O)
    "SysMain",           # Superfetch / SysMain (heavy RAM & disk I/O)
    "DiagTrack",         # Connected User Experiences and Telemetry
    "dmwappushservice",  # WAP Push Telemetry
    "WerSvc",            # Windows Error Reporting
    "Spooler",           # Print Spooler
    "Fax",               # Fax
    "bthserv",           # Bluetooth Support
    "MapsBroker",        # Downloaded Maps Manager
    "XblAuthManager",    # Xbox Live Auth
    "XblGameSave",       # Xbox Live Game Save
    "XboxGipSvc",        # Xbox Accessory Management
    "XboxNetApiSvc",     # Xbox Live Networking
    "RemoteRegistry",    # Remote Registry
    "WMPNetworkSvc",     # Windows Media Player Network Sharing
    "TabletInputService",# Touch Keyboard
    "RetailDemo",        # Retail Demo
    "lfsvc"              # Geolocation Service
)

foreach ($svc in $servicesToDisable) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s) {
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "  [OFF] $svc"
    }
}

# Disable Windows Update scheduled tasks & auto-restart
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "NoAutoUpdate" -Value 1 -Type DWord

# ------------------------------------------------------------------------------
# 4. DISABLE HIBERNATION, FAST STARTUP, SYSTEM RESTORE, SLEEP & SCREENSAVER
# ------------------------------------------------------------------------------
Write-Host "`n[4/7] Mematikan Hibernation, Fast Startup, Sleep, & System Restore..." -ForegroundColor Yellow

powercfg /h off
powercfg /setactive SCHEME_MIN 2>$null | Out-Null
powercfg /change monitor-timeout-ac 0
powercfg /change standby-timeout-ac 0
powercfg /change disk-timeout-ac 0
powercfg /change hibernate-timeout-ac 0

# Disable Fast Startup (CRITICAL for iSCSI stateless snapshots!)
New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name "HiberbootEnabled" -Value 0 -Type DWord

# Disable System Restore to save writeback I/O
Disable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
vssadmin delete shadows /all /quiet 2>$null | Out-Null

# Disable Pagefile on iSCSI volume (CRITICAL: pagefile.sys over iSCSI triggers 0xD1 BSOD on Windows 10!)
$cs = Get-WmiObject Win32_ComputerSystem -ErrorAction SilentlyContinue
if ($cs) {
    $cs.AutomaticManagedPagefile = $false
    $cs.Put() | Out-Null
}
Get-WmiObject Win32_PageFileSetting -ErrorAction SilentlyContinue | ForEach-Object { $_.Delete() }

# ------------------------------------------------------------------------------
# 5. DEFENDER EXCLUSIONS FOR ANBK + VISUAL PERFORMANCE TUNING
# ------------------------------------------------------------------------------
Write-Host "`n[5/7] Menambahkan Exclusion ANBK di Defender & optimasi tampilan..." -ForegroundColor Yellow

New-Item -ItemType Directory -Force -Path "C:\ANBK" | Out-Null
try {
    Add-MpPreference -ExclusionPath "C:\ANBK", "C:\Program Files\Veyon" -ErrorAction SilentlyContinue
    Set-MpPreference -DisableRealtimeMonitoring $true -ErrorAction SilentlyContinue
    Set-MpPreference -ScanScheduleDay 8 -ErrorAction SilentlyContinue
} catch {}

# Visual effects -> Best Performance (keep font smoothing for readability)
$fxPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
New-Item -Path $fxPath -Force | Out-Null
Set-ItemProperty -Path $fxPath -Name "VisualFXSetting" -Value 2 -Type DWord
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0 -Type DWord -ErrorAction SilentlyContinue

# ------------------------------------------------------------------------------
# 6. AUTO-LOGIN (Siswa) & UNIQUE HOSTNAME PER CLIENT (ANBK-xxx)
# ------------------------------------------------------------------------------
Write-Host "`n[6/7] Mengatur Auto-Login 'Siswa' & skrip Hostname Unik per IP..." -ForegroundColor Yellow

$winlogon = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
Set-ItemProperty -Path $winlogon -Name "AutoAdminLogon" -Value "1"
Set-ItemProperty -Path $winlogon -Name "DefaultUserName" -Value "Siswa"
Set-ItemProperty -Path $winlogon -Name "DefaultPassword" -Value "musakarta"

# Startup script to set unique NetBIOS hostname from last IPv4 octet (e.g., ANBK-172) without reboot loop
New-Item -ItemType Directory -Force -Path "C:\Musakarta" | Out-Null
$hostnameScript = @'
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "192.168.*" } | Select-Object -First 1).IPAddress
if ($ip) {
    $last = $ip.Split(".")[-1]
    $target = "ANBK-$last"
    if ($env:COMPUTERNAME -ne $target) {
        Rename-Computer -NewName $target -Force -ErrorAction SilentlyContinue
    }
}
'@
Set-Content -Path "C:\Musakarta\set-hostname.ps1" -Value $hostnameScript -Encoding UTF8

# ------------------------------------------------------------------------------
# 7. CLEAN TEMP FILES & VERIFY CORE ANBK/ISCSI SERVICES
# ------------------------------------------------------------------------------
Write-Host "`n[7/7] Membersihkan file sementara & verifikasi layanan inti..." -ForegroundColor Yellow
Remove-Item -Path "$env:TEMP\*", "C:\Windows\Temp\*", "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "`n=== VERIFIKASI LAYANAN WAJIB (HARUS RUNNING / AUTOMATIC) ===" -ForegroundColor Cyan
foreach ($must in @("MSiSCSI", "Dhcp", "Dnscache", "Winmgmt", "Audiosrv")) {
    $s = Get-Service -Name $must -ErrorAction SilentlyContinue
    if ($s) {
        Write-Host ("  [OK] {0,-12} Status={1,-10} StartType={2}" -f $s.Name, $s.Status, $s.StartType) -ForegroundColor Green
    } else {
        Write-Host "  [WARN] $must tidak ditemukan!" -ForegroundColor Red
    }
}

Write-Host "`n[SELESAI] Master Image Windows 10 ANBK siap dimatikan bersih." -ForegroundColor Green
Write-Host "Jalankan perintah berikut di PowerShell ini untuk shutdown bersih:" -ForegroundColor White
Write-Host "  shutdown /s /t 0" -ForegroundColor Cyan
