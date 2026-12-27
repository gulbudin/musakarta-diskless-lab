<#
.SYNOPSIS
    Smart Auto-Sync for Exambrowser Client ANBK from Musakarta Diskless Server (HTTP :8080/anbk/).
    - Checks server Content-Length via lightweight HEAD request first (~20 ms).
    - Skips 80 MB download & extraction if C:\ANBK already matches the server bundle (zero boot lag across 30 PCs!).
    - Automatically downloads & extracts whenever a new/updated package is uploaded to the server or -Force is passed.
#>
param(
    [string]$ServerIp = "192.168.20.186",
    [int]$HttpPort = 8080,
    [switch]$Force
)

$ErrorActionPreference = "SilentlyContinue"
$AnbkDir   = "C:\ANBK"
$StampFile = Join-Path $AnbkDir ".sync_stamp"
$BaseUrl   = "http://${ServerIp}:${HttpPort}/anbk"
New-Item -ItemType Directory -Force -Path $AnbkDir | Out-Null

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
        $compat = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
        New-Item -Path $compat -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path $compat -Name $exe.FullName -Value "~ RUNASADMIN" -Type String -ErrorAction SilentlyContinue
        return $exe.FullName
    }
    return $null
}

$localStamp = if (Test-Path $StampFile) { (Get-Content $StampFile -Raw).Trim() } else { "" }
$hasLocalExe = [bool](Get-ChildItem -Path $AnbkDir -Filter "ExamBrowser.exe" -Recurse | Select-Object -First 1)

# 1. Probe server for exambro-anbk.zip first via lightweight HEAD
$zipUrl = "$BaseUrl/exambro-anbk.zip"
$synced = $false
$zipHead = $null
try { $zipHead = Invoke-WebRequest -Uri $zipUrl -Method Head -TimeoutSec 4 -UseBasicParsing } catch {}

if ($zipHead -and $zipHead.StatusCode -eq 200) {
    $remoteLen = [string]$zipHead.Headers["Content-Length"]
    $remoteStamp = "zip:$remoteLen"
    if (-not $Force -and $hasLocalExe -and $remoteLen -and ($localStamp -eq $remoteStamp)) {
        Write-Output "SYNC_UPTODATE: $remoteStamp"
        exit 0
    }
    $zipTmp = "$env:TEMP\exambro-anbk.zip"
    try {
        Invoke-WebRequest -Uri $zipUrl -OutFile $zipTmp -TimeoutSec 30 -UseBasicParsing
        if ((Test-Path $zipTmp) -and ((Get-Item $zipTmp).Length -gt 102400)) {
            Get-ChildItem -Path $AnbkDir -Force | Remove-Item -Recurse -Force
            Expand-Archive -Path $zipTmp -DestinationPath $AnbkDir -Force
            Remove-Item -Force $zipTmp
            Set-Content -Path $StampFile -Value $remoteStamp -Encoding ASCII -NoNewline
            $synced = $true
        }
    } catch {}
}

# 2. Fallback to standalone Exambrowser.exe if .zip not found on server
if (-not $synced) {
    $exeUrl = "$BaseUrl/Exambrowser.exe"
    $exeHead = $null
    try { $exeHead = Invoke-WebRequest -Uri $exeUrl -Method Head -TimeoutSec 4 -UseBasicParsing } catch {}
    if ($exeHead -and $exeHead.StatusCode -eq 200) {
        $remoteLen = [string]$exeHead.Headers["Content-Length"]
        $remoteStamp = "exe:$remoteLen"
        if (-not $Force -and $hasLocalExe -and $remoteLen -and ($localStamp -eq $remoteStamp)) {
            Write-Output "SYNC_UPTODATE: $remoteStamp"
            exit 0
        }
        try {
            $exeOut = Join-Path $AnbkDir "Exambrowser.exe"
            Invoke-WebRequest -Uri $exeUrl -OutFile $exeOut -TimeoutSec 30 -UseBasicParsing
            if ((Test-Path $exeOut) -and ((Get-Item $exeOut).Length -gt 102400)) {
                Set-Content -Path $StampFile -Value $remoteStamp -Encoding ASCII -NoNewline
                $synced = $true
            }
        } catch {}
    }
}

$foundExe = Update-AnbkShortcut
if ($foundExe) {
    Write-Output "SYNC_OK: $foundExe"
} else {
    Write-Output "SYNC_STANDBY: Belum ada paket Exambrowser di $BaseUrl"
}
