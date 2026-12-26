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

# Wait 14 seconds so verification screenshot captures the clean desktop (minimize PowerShell first!)
$ws = New-Object -ComObject Shell.Application
$ws.MinimizeAll()
Start-Sleep -Seconds 14
shutdown /s /t 0
