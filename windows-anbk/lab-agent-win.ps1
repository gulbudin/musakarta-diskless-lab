<#
.SYNOPSIS
    Musakarta Diskless Lab Agent for Windows 10 ANBK (HTTP Port 9898)
    100% API-compatible with Musakarta Laravel Filament Web Admin Panel (LabOverview.php):
      GET  /status       -> {"hostname": "...", "app": "...", "user": "Siswa", "os": "Windows 10 ANBK"}
      POST /open/anbk    -> Syncs (if needed) & launches Exambrowser ANBK on student desktop
      POST /open/mycbt   -> Launches Exambrowser ANBK (or MyCBT in Chrome/Edge if no ANBK binary)
      POST /open/spmb    -> Launches Exambrowser ANBK / SPMB
      POST /sync-anbk    -> Pulls latest Exambrowser ANBK from server :8080/anbk/
      POST /close        -> Closes Exambrowser / browser cleanly
      POST /lock         -> Locks workstation screen
      POST /unlock       -> Dismisses lock / wakes display
      POST /restart      -> Immediate mass restart (shutdown /r /t 1 /f)
      POST /shutdown     -> Immediate mass shutdown (shutdown /s /t 1 /f)
      POST /exec         -> Remote PowerShell/CMD execution for proctor/admin
#>
$ErrorActionPreference = "SilentlyContinue"
$Port = 9898
$AnbkDir = "C:\ANBK"
$SyncScript = "C:\Musakarta\sync-anbk.ps1"

function Find-AnbkExe {
    $exe = Get-ChildItem -Path $AnbkDir -Filter "ExamBrowser.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $exe) {
        $exe = Get-ChildItem -Path $AnbkDir -Filter "*.exe" -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match "exambro|anbk" -and $_.Name -notmatch "unins|setup|service|cam" } |
            Select-Object -First 1
    }
    return $exe
}

function Get-ActiveApp {
    $procs = Get-Process -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ProcessName
    if ($procs -match "ExamBrowser|Exambro|runningexam|elekbrowser|SEB|SafeExam") { return "Exambrowser ANBK" }
    if ($procs -contains "chrome") { return "Google Chrome" }
    if ($procs -contains "msedge") { return "Microsoft Edge" }
    return "Windows ANBK (Idle)"
}

function Launch-Anbk {
    $exe = Find-AnbkExe
    if (-not $exe -and (Test-Path $SyncScript)) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $SyncScript | Out-Null
        $exe = Find-AnbkExe
    }
    if ($exe) {
        Start-Process -FilePath $exe.FullName -WorkingDirectory $exe.DirectoryName
        return "opened_anbk:$($exe.Name)"
    }
    return "no_anbk_binary_yet"
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://+:${Port}/")
try {
    $listener.Start()
} catch {
    # Fallback to localhost-free wildcard if urlacl missing
    netsh http add urlacl url="http://+:${Port}/" user=Everyone | Out-Null
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://+:${Port}/")
    $listener.Start()
}

while ($listener.IsListening) {
    try {
        $ctx = $listener.GetContext()
        $req = $ctx.Request
        $resp = $ctx.Response
        $path = $req.Url.AbsolutePath.TrimEnd('/')
        if ([string]::IsNullOrEmpty($path)) { $path = "/" }

        $result = @{ status = "ok" }

        if ($req.HttpMethod -eq "GET" -and ($path -eq "/status" -or $path -eq "/")) {
            $result = @{
                hostname = $env:COMPUTERNAME
                app      = (Get-ActiveApp)
                user     = $env:USERNAME
                os       = "Windows 10 ANBK"
            }
        }
        elseif ($req.HttpMethod -eq "POST") {
            switch ($path) {
                "/open/anbk" {
                    $result["action"] = (Launch-Anbk)
                }
                "/open/mycbt" {
                    $result["action"] = (Launch-Anbk)
                }
                "/open/spmb" {
                    $result["action"] = (Launch-Anbk)
                }
                "/sync-anbk" {
                    if (Test-Path $SyncScript) {
                        $vbs = "C:\Musakarta\run-hidden.vbs"
                        if (Test-Path $vbs) {
                            Start-Process -FilePath "wscript.exe" -ArgumentList "//B", "//Nologo", "`"$vbs`"", "`"$SyncScript`"", "-Force" -WindowStyle Hidden
                        } else {
                            Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden", "-File", "`"$SyncScript`"", "-Force" -WindowStyle Hidden
                        }
                        $result["action"] = "sync_started"
                    }
                }
                "/close" {
                    Get-Process -ErrorAction SilentlyContinue | Where-Object {
                        $_.ProcessName -match "ExamBrowser|Exambro|runningexam|ExamServices|ExamCam|elekbrowser|chrome|msedge"
                    } | Stop-Process -Force -ErrorAction SilentlyContinue
                    $result["action"] = "closed"
                }
                "/lock" {
                    Start-Process -FilePath "rundll32.exe" -ArgumentList "user32.dll,LockWorkStation"
                    $result["action"] = "locked"
                }
                "/unlock" {
                    $result["action"] = "unlock_requested"
                }
                "/restart" {
                    Start-Process -FilePath "shutdown.exe" -ArgumentList "/r", "/t", "1", "/f" -WindowStyle Hidden
                    $result["action"] = "restarting"
                }
                "/shutdown" {
                    Start-Process -FilePath "shutdown.exe" -ArgumentList "/s", "/t", "1", "/f" -WindowStyle Hidden
                    $result["action"] = "shutting_down"
                }
                "/exec" {
                    $reader = New-Object System.IO.StreamReader($req.InputStream, [System.Text.Encoding]::UTF8)
                    $body = $reader.ReadToEnd()
                    $reader.Close()
                    $payload = $body | ConvertFrom-Json
                    if ($payload.cmd) {
                        $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $payload.cmd 2>&1 | Out-String
                        $result["action"] = "executed"
                        $result["output"] = $out.Trim()
                    }
                }
                default {
                    $resp.StatusCode = 404
                    $result = @{ status = "error"; error = "not_found" }
                }
            }
        }

        $json = $result | ConvertTo-Json -Compress
        $buf = [System.Text.Encoding]::UTF8.GetBytes($json)
        $resp.ContentType = "application/json; charset=utf-8"
        $resp.ContentLength64 = $buf.Length
        $resp.OutputStream.Write($buf, 0, $buf.Length)
        $resp.OutputStream.Close()
    } catch {
        try { $ctx.Response.Close() } catch {}
    }
}
