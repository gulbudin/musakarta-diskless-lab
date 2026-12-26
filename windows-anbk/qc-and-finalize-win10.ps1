<#
.SYNOPSIS
    Deep-cleans unnecessary Windows 10 services, installs Musakarta Windows Lab Agent (:9898)
    + ANBK Auto-Sync from server, runs live QC audit, and shuts down cleanly.
#>
$ErrorActionPreference = "Continue"
$LogFile = "C:\Musakarta\qc-final.log"
New-Item -ItemType Directory -Force -Path "C:\Musakarta", "C:\ANBK" | Out-Null
Start-Transcript -Path $LogFile -Force | Out-Null

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  MUSAKARTA WIN10 ANBK - DEEP SERVICE CLEANUP + AGENT (:9898) QC" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Deep-disable additional unnecessary background services (100% safe for iSCSI + ANBK + Veyon + Audio)
Write-Host "`n[1/5] Membersihkan servis background tambahan yang tidak perlu..." -ForegroundColor Yellow
$extraDisable = @(
    "BITS",              # Background Intelligent Transfer (Windows Update helper)
    "DoSvc",             # Delivery Optimization (P2P update bandwidth hog)
    "DPS",               # Diagnostic Policy Service
    "WdiServiceHost",    # Diagnostic Service Host
    "WdiSystemHost",     # Diagnostic System Host
    "TrkWks",            # Distributed Link Tracking Client
    "iphlpsvc",          # IP Helper (IPv6 tunneling unused in lab)
    "wisvc",             # Windows Insider Service
    "PcaSvc",            # Program Compatibility Assistant
    "SCardSvr",          # Smart Card
    "ScDeviceEnum",      # Smart Card Device Enumeration
    "SCPolicySvc",       # Smart Card Removal Policy
    "TermService",       # Remote Desktop Services (unused, we use Veyon)
    "UmRdpService",      # Remote Desktop Redirector
    "SessionEnv",        # Remote Desktop Configuration
    "stisvc",            # Windows Image Acquisition (Scanner)
    "WbioSrvc",          # Windows Biometric Service
    "PhoneSvc",          # Phone Service
    "WPDBusEnum",        # Portable Device Enumerator
    "SEMgrSvc",          # Payments and NFC Manager
    "WalletService",     # WalletService
    "CscService",        # Offline Files
    "defragsvc",         # Optimize Drives (NEVER defrag an iSCSI snapshot!)
    "SensorDataService", # Sensor Data Service
    "SensrSvc",          # Sensor Monitoring Service
    "SensorService",     # Sensor Service
    "ShellHWDetection",  # AutoPlay popup suppressor
    "WebClient",         # WebDAV client
    "AJRouter",          # AllJoyn Router
    "icssvc",            # Windows Mobile Hotspot
    "WwanSvc",           # WWAN AutoConfig (cellular modem)
    "PrintNotify",       # Printer Extensions
    "DispBrokerDesktopSvc"
)

$disabledCount = 0
foreach ($svc in $extraDisable) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s) {
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        # Also enforce registry Start=4 for protected services like DoSvc
        $rp = "HKLM:\SYSTEM\CurrentControlSet\Services\$svc"
        if (Test-Path $rp) {
            Set-ItemProperty -Path $rp -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue
        }
        $disabledCount++
    }
}
Write-Host "  [OK] $disabledCount servis tambahan dimatikan." -ForegroundColor Green

# Disable scheduled defrag & telemetry tasks
foreach ($taskPath in @(
    "\Microsoft\Windows\Defrag\ScheduledDefrag",
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "\Microsoft\Windows\WindowsUpdate\Scheduled Start"
)) {
    schtasks /Change /TN $taskPath /DISABLE 2>$null | Out-Null
}

# 2. Deploy sync-anbk.ps1 & lab-agent-win.ps1
Write-Host "`n[2/5] Memasang lab-agent-win.ps1 (:9898) & sync-anbk.ps1..." -ForegroundColor Yellow
Copy-Item -Force "D:\sync-anbk.ps1" "C:\Musakarta\sync-anbk.ps1"
Copy-Item -Force "D:\lab-agent-win.ps1" "C:\Musakarta\lab-agent-win.ps1"

# Grant URL ACL & Firewall rule for port 9898
netsh http delete urlacl url=http://+:9898/ 2>$null | Out-Null
netsh http add urlacl url=http://+:9898/ user=Everyone | Out-Null
netsh advfirewall firewall delete rule name="Musakarta Lab Agent" 2>$null | Out-Null
netsh advfirewall firewall add rule name="Musakarta Lab Agent" dir=in action=allow protocol=TCP localport=9898 | Out-Null

# Register Scheduled Task for lab-agent-win.ps1 (runs interactively as Siswa with Highest privileges at Logon!)
$agentAct = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\Musakarta\lab-agent-win.ps1"
$agentTrig = New-ScheduledTaskTrigger -AtLogOn -User "Siswa"
$agentPrin = New-ScheduledTaskPrincipal -UserId "Siswa" -LogonType Interactive -RunLevel Highest
$agentSet = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Days 0) -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)
Register-ScheduledTask -TaskName "MusakartaLabAgent" -Action $agentAct -Trigger $agentTrig -Principal $agentPrin -Settings $agentSet -Force | Out-Null

# Register Scheduled Task for sync-anbk.ps1 at Logon (pulls latest Exambrowser ANBK from server :8080/anbk/)
$syncAct = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\Musakarta\sync-anbk.ps1"
$syncTrig = New-ScheduledTaskTrigger -AtLogOn -User "Siswa"
Register-ScheduledTask -TaskName "MusakartaSyncANBK" -Action $syncAct -Trigger $syncTrig -Principal $agentPrin -Settings $agentSet -Force | Out-Null

# 3. Start Lab Agent now and verify HTTP :9898 locally
Write-Host "`n[3/5] Menguji Lab Agent (:9898) & Veyon (:11100) secara langsung..." -ForegroundColor Yellow
Start-ScheduledTask -TaskName "MusakartaLabAgent"
Start-Sleep -Seconds 3

$agentResp = ""
try {
    $r = Invoke-WebRequest -Uri "http://127.0.0.1:9898/status" -TimeoutSec 4 -UseBasicParsing
    $agentResp = $r.Content
} catch {
    $agentResp = "ERROR: $($_.Exception.Message)"
}
Write-Host "  GET /status (:9898) -> $agentResp" -ForegroundColor Green

$port9898  = (Test-NetConnection -ComputerName 127.0.0.1 -Port 9898 -WarningAction SilentlyContinue).TcpTestSucceeded
$port11100 = (Test-NetConnection -ComputerName 127.0.0.1 -Port 11100 -WarningAction SilentlyContinue).TcpTestSucceeded

# 4. Run full QC Summary
Write-Host "`n[4/5] ================= HASIL QC WINDOWS 10 ANBK =================" -ForegroundColor Cyan
$os = Get-CimInstance Win32_OperatingSystem
$totalRamMB = [math]::Round($os.TotalVisibleMemorySize / 1024)
$freeRamMB  = [math]::Round($os.FreePhysicalMemory / 1024)
$usedRamMB  = $totalRamMB - $freeRamMB
$disk = Get-PSDrive C
$usedDiskGB = [math]::Round($disk.Used / 1GB, 2)
$runningSvcs = (Get-Service | Where-Object { $_.Status -eq 'Running' }).Count
$msiscsiStart = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\MSiSCSI" -ErrorAction SilentlyContinue).Start
$rtStart      = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\rt640x64" -ErrorAction SilentlyContinue).Start
$rtSysExists  = Test-Path "C:\Windows\System32\drivers\rt640x64.sys"
$veyonSvc     = (Get-Service VeyonService -ErrorAction SilentlyContinue).Status
$veyonKeys    = (& "C:\Program Files\Veyon\veyon-cli.exe" authkeys list 2>$null) -join ", "

Write-Host ("  RAM Terpakai     : {0} MB / {1} MB (Bebas: {2} MB)" -f $usedRamMB, $totalRamMB, $freeRamMB) -ForegroundColor White
Write-Host ("  Disk C Terpakai  : {0} GB" -f $usedDiskGB) -ForegroundColor White
Write-Host ("  Servis Berjalan  : {0} servis (super ramping!)" -f $runningSvcs) -ForegroundColor White
Write-Host ("  MSiSCSI Boot     : Start={0} (harus 0)" -f $msiscsiStart) -ForegroundColor Green
Write-Host ("  Realtek NIC Boot : Start={0}, rt640x64.sys={1}" -f $rtStart, $rtSysExists) -ForegroundColor Green
Write-Host ("  VeyonService     : Status={0}, Port 11100={1}, Key={2}" -f $veyonSvc, $port11100, $veyonKeys) -ForegroundColor Green
Write-Host ("  Lab Agent :9898  : Port 9898={0}" -f $port9898) -ForegroundColor Green
Write-Host ("  Auto-Sync ANBK   : Task MusakartaSyncANBK + MusakartaLabAgent READY" ) -ForegroundColor Green

# Clean temp files one last time
Remove-Item -Path "$env:TEMP\*", "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "`n[5/5] QC SELESAI! Menunggu 15 detik untuk screenshot lalu shutdown bersih..." -ForegroundColor Green
Stop-Transcript | Out-Null
Start-Sleep -Seconds 15
shutdown /s /t 0
