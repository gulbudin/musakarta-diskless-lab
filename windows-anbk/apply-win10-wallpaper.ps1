<#
.SYNOPSIS
    Installs and applies the Musakarta Windows 10 ANBK Emerald wallpaper permanently on the VM.
#>
$ErrorActionPreference = "Continue"
New-Item -ItemType Directory -Force -Path "C:\Musakarta" | Out-Null

$src = "D:\wallpaper-win10-anbk.png"
$dst = "C:\Musakarta\wallpaper-win10-anbk.png"
Copy-Item -Force $src $dst

# Set per-user Desktop wallpaper (Fill mode = 10)
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "Wallpaper" -Value $dst
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "WallpaperStyle" -Value "10"
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "TileWallpaper" -Value "0"

# Enforce via User Policy so wallpaper stays locked and consistent on every diskless boot (Fill = 4)
$polPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System"
New-Item -Path $polPath -Force | Out-Null
Set-ItemProperty -Path $polPath -Name "Wallpaper" -Value $dst -Type String
Set-ItemProperty -Path $polPath -Name "WallpaperStyle" -Value "4" -Type String

# Refresh desktop wallpaper immediately via Win32 SystemParametersInfo
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
[Wallpaper]::SystemParametersInfo(0x0014, 0, $dst, 0x01 -bor 0x02) | Out-Null
rundll32.exe user32.dll, UpdatePerUserSystemParameters 1, True

# Also apply crisp (non-blurred) Musakarta wallpaper to Welcome / Sign-in & Lock Screen
Add-Type -AssemblyName System.Drawing
$lockJpg = "C:\Musakarta\lockscreen-win10-anbk.jpg"
$img = [System.Drawing.Image]::FromFile($dst)
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]95)
$img.Save($lockJpg, $codec, $ep)
$img.Dispose()

$csp = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP"
New-Item -Path $csp -Force | Out-Null
Set-ItemProperty -Path $csp -Name "LockScreenImagePath"   -Value $lockJpg -Type String -Force
Set-ItemProperty -Path $csp -Name "LockScreenImageUrl"    -Value $lockJpg -Type String -Force
Set-ItemProperty -Path $csp -Name "LockScreenImageStatus" -Value 1        -Type DWord  -Force

$polPers = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization"
New-Item -Path $polPers -Force | Out-Null
Set-ItemProperty -Path $polPers -Name "LockScreenImage"       -Value $lockJpg -Type String -Force
Set-ItemProperty -Path $polPers -Name "NoChangingLockScreen"  -Value 1        -Type DWord  -Force
Set-ItemProperty -Path $polPers -Name "NoLockScreenCamera"    -Value 1        -Type DWord  -Force
Set-ItemProperty -Path $polPers -Name "NoLockScreenSlideshow" -Value 1        -Type DWord  -Force

$polSys = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
New-Item -Path $polSys -Force | Out-Null
Set-ItemProperty -Path $polSys -Name "DisableAcrylicBackgroundOnLogon" -Value 1 -Type DWord -Force
Set-ItemProperty -Path $polSys -Name "DisableLogonBackgroundImage"     -Value 0 -Type DWord -Force

$img100 = "C:\Windows\Web\Screen\img100.jpg"
if (Test-Path $img100) {
    takeown /f $img100 /a | Out-Null
    icacls $img100 /grant Administrators:F | Out-Null
    Copy-Item -Force $lockJpg $img100
}

# Wait 14 seconds so verification screenshot captures the clean desktop (minimize PowerShell first!)
$ws = New-Object -ComObject Shell.Application
$ws.MinimizeAll()
Start-Sleep -Seconds 14
shutdown /s /t 0
