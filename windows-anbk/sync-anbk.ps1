<#
.SYNOPSIS
    Auto-syncs latest Exambrowser Client ANBK package from Musakarta Diskless Server (HTTP :8080/anbk/)
    into C:\ANBK\ and creates a ready-to-click Desktop shortcut.
#>
param(
    [string]$ServerIp = "192.168.20.186",
    [int]$HttpPort = 8080
)

$ErrorActionPreference = "SilentlyContinue"
$AnbkDir = "C:\ANBK"
$BaseUrl = "http://${ServerIp}:${HttpPort}/anbk"
New-Item -ItemType Directory -Force -Path $AnbkDir | Out-Null

# Helper: create Desktop shortcut for the detected Exambrowser .exe
function Update-AnbkShortcut {
    $exe = Get-ChildItem -Path $AnbkDir -Filter "ExamBrowser.exe" -Recurse | Select-Object -First 1
    if (-not $exe) {
        $exe = Get-ChildItem -Path $AnbkDir -Filter "*.exe" -Recurse |
            Where-Object { $_.Name -match "exambro|anbk" -and $_.Name -notmatch "unins|setup|service|cam" } |
            Select-Object -First 1
    }
    if ($exe) {
        $ws = New-Object -ComObject WScript.Shell
        $sc = $ws.CreateShortcut("C:\Users\Public\Desktop\Exambrowser ANBK.lnk")
        $sc.TargetPath = $exe.FullName
        $sc.WorkingDirectory = $exe.DirectoryName
        $sc.IconLocation = "$($exe.FullName),0"
        $sc.Description = "Jalankan Exambrowser Client ANBK"
        $sc.Save()
        # Ensure ExamBrowser.exe runs elevated (required by Kemendikdasmen ANBK)
        $compat = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
        New-Item -Path $compat -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path $compat -Name $exe.FullName -Value "~ RUNASADMIN" -Type String -ErrorAction SilentlyContinue
        return $exe.FullName
    }
    return $null
}

# Try pulling exambro-anbk.zip first (preferred bundle), fallback to Exambrowser.exe
$zipTmp = "$env:TEMP\exambro-anbk.zip"
$synced = $false

try {
    Invoke-WebRequest -Uri "$BaseUrl/exambro-anbk.zip" -OutFile $zipTmp -TimeoutSec 10 -UseBasicParsing
    if ((Test-Path $zipTmp) -and ((Get-Item $zipTmp).Length -gt 102400)) {
        Get-ChildItem -Path $AnbkDir -Force | Remove-Item -Recurse -Force
        Expand-Archive -Path $zipTmp -DestinationPath $AnbkDir -Force
        Remove-Item -Force $zipTmp
        $synced = $true
    }
} catch {}

if (-not $synced) {
    try {
        $exeOut = Join-Path $AnbkDir "Exambrowser.exe"
        Invoke-WebRequest -Uri "$BaseUrl/Exambrowser.exe" -OutFile $exeOut -TimeoutSec 10 -UseBasicParsing
        if ((Test-Path $exeOut) -and ((Get-Item $exeOut).Length -gt 102400)) {
            $synced = $true
        }
    } catch {}
}

$foundExe = Update-AnbkShortcut
if ($foundExe) {
    Write-Output "SYNC_OK: $foundExe"
} else {
    Write-Output "SYNC_STANDBY: Belum ada paket Exambrowser di $BaseUrl"
}
