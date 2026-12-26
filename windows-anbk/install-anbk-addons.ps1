<#
.SYNOPSIS
    Installs Veyon 4.7.5 Service + musakarta public key, pre-stages Realtek RTL8111/8168 Boot-Start NIC driver
    for iSCSI SAN Boot (ASRock & Gigabyte), creates startup hostname task, and prepares C:\ANBK folder.
#>
$ErrorActionPreference = "Continue"
$LogFile = "C:\Musakarta\addons.log"
New-Item -ItemType Directory -Force -Path "C:\Musakarta", "C:\ANBK" | Out-Null
Start-Transcript -Path $LogFile -Force | Out-Null

Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "  MUSAKARTA ANBK MASTER - INSTALLING VEYON + REALTEK iSCSI" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan

# 1. Silent install Veyon 4.7.5 Service (without Master GUI)
Write-Host "`n[1/5] Memasang Veyon 4.7.5 Service..." -ForegroundColor Yellow
$veyonExe = "D:\veyon-4.7.5.0-win64-setup.exe"
if (Test-Path $veyonExe) {
    $p = Start-Process -FilePath $veyonExe -ArgumentList "/S", "/NoMaster" -Wait -PassThru
    Write-Host "  Veyon installer exit code: $($p.ExitCode)"
} else {
    Write-Host "  [WARN] $veyonExe tidak ditemukan!" -ForegroundColor Red
}

Start-Sleep -Seconds 3
$veyonCli = "C:\Program Files\Veyon\veyon-cli.exe"
if (Test-Path $veyonCli) {
    Write-Host "  Mengimpor kunci publik musakarta & mengonfigurasi Key Auth..."
    & $veyonCli authkeys delete musakarta/public 2>$null | Out-Null
    & $veyonCli authkeys import musakarta/public "D:\musakarta_public_key.pem"
    & $veyonCli config set Authentication/Method 1
    & $veyonCli config set Service/HideTrayIcon true
    & $veyonCli config set Network/PrimaryServicePort 11100
    & $veyonCli service restart
    Start-Sleep -Seconds 2
    & $veyonCli authkeys list
    Get-Service VeyonService | Format-Table Name, Status, StartType -AutoSize
    # Allow Veyon port 11100 through Windows Firewall
    netsh advfirewall firewall delete rule name="Veyon Service" 2>$null | Out-Null
    netsh advfirewall firewall add rule name="Veyon Service" dir=in action=allow protocol=TCP localport=11100 | Out-Null
} else {
    Write-Host "  [ERR] veyon-cli.exe tidak ditemukan setelah instalasi!" -ForegroundColor Red
}

# 2. Pre-stage inbox Realtek RTL8111/8168 driver (rt640x64.sys) as Boot-Start (Start=0) for iSCSI SAN boot
Write-Host "`n[2/5] Menyiapkan driver LAN Realtek RTL8111/8168 (rt640x64) untuk iSCSI Boot..." -ForegroundColor Yellow
$rtInf = Get-ChildItem "C:\Windows\System32\DriverStore\FileRepository" -Filter "rt640x64.sys" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($rtInf) {
    Copy-Item -Force $rtInf.FullName "C:\Windows\System32\drivers\rt640x64.sys"
    Write-Host "  [OK] Disalin: $($rtInf.FullName) -> C:\Windows\System32\drivers\rt640x64.sys"
} else {
    Write-Host "  [INFO] rt640x64.sys dicek dari D:\Drivers\Realtek..."
    if (Test-Path "D:\Drivers\Realtek\rt640x64.sys") {
        Copy-Item -Force "D:\Drivers\Realtek\rt640x64.sys" "C:\Windows\System32\drivers\rt640x64.sys"
        Write-Host "  [OK] Disalin dari D:\Drivers\Realtek\rt640x64.sys"
    }
}

$rtSvc = "HKLM:\SYSTEM\CurrentControlSet\Services\rt640x64"
New-Item -Path $rtSvc -Force | Out-Null
Set-ItemProperty -Path $rtSvc -Name "DisplayName" -Value "Realtek PCIe GbE Family Controller (iSCSI Boot)" -Type String
Set-ItemProperty -Path $rtSvc -Name "ErrorControl" -Value 1 -Type DWord
Set-ItemProperty -Path $rtSvc -Name "Group" -Value "NDIS" -Type String
Set-ItemProperty -Path $rtSvc -Name "ImagePath" -Value "System32\drivers\rt640x64.sys" -Type ExpandString
Set-ItemProperty -Path $rtSvc -Name "Start" -Value 0 -Type DWord
Set-ItemProperty -Path $rtSvc -Name "Type" -Value 1 -Type DWord

# Also ensure inbox Intel Gigabit (e1i65x64 / e1dexpress) if present is Start=0
foreach ($drv in @("e1i65x64", "e1dexpress", "e1cexpress")) {
    $p = "HKLM:\SYSTEM\CurrentControlSet\Services\$drv"
    if (Test-Path $p) {
        Set-ItemProperty -Path $p -Name "Start" -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }
}

# 3. Register startup Scheduled Task for unique ANBK-xxx hostname per IP
Write-Host "`n[3/5] Mendaftarkan Scheduled Task Hostname Unik (ANBK-xxx)..." -ForegroundColor Yellow
if (Test-Path "C:\Musakarta\set-hostname.ps1") {
    $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\Musakarta\set-hostname.ps1"
    $trigger = New-ScheduledTaskTrigger -AtStartup
    $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
    Register-ScheduledTask -TaskName "MusakartaANBKHostname" -Action $action -Trigger $trigger -Principal $principal -Force | Out-Null
    Write-Host "  [OK] Scheduled Task MusakartaANBKHostname terdaftar."
}

# 4. Create helpful Desktop shortcut to C:\ANBK for Exambrowser Client ANBK
Write-Host "`n[4/5] Menyiapkan folder C:\ANBK & shortcut Desktop..." -ForegroundColor Yellow
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut("C:\Users\Public\Desktop\Exambrowser ANBK (Folder).lnk")
$sc.TargetPath = "C:\ANBK"
$sc.Description = "Taruh & jalankan Exambrowser Client ANBK di sini"
$sc.Save()

# 5. Re-run prepare-anbk-iscsi.ps1 to guarantee all 20 heavy services stay disabled & iSCSI Boot Start=0
Write-Host "`n[5/5] Verifikasi ulang prepare-anbk-iscsi.ps1..." -ForegroundColor Yellow
if (Test-Path "D:\prepare-anbk-iscsi.ps1") {
    Copy-Item -Force "D:\prepare-anbk-iscsi.ps1" "C:\Musakarta\prepare-anbk-iscsi.ps1"
}
if (Test-Path "C:\Musakarta\prepare-anbk-iscsi.ps1") {
    & "C:\Musakarta\prepare-anbk-iscsi.ps1"
}

Write-Host "`n================ ADDONS INSTALL COMPLETE ================" -ForegroundColor Green
Stop-Transcript | Out-Null

# Signal completion clearly on screen and shutdown cleanly after 8 seconds
Write-Host "DONE! Shutting down cleanly in 8 seconds..." -ForegroundColor Green
Start-Sleep -Seconds 8
shutdown /s /t 0
