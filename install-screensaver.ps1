#Requires -RunAsAdministrator
<#
    Installs FlipClockSaver (Electron build) as the Windows screensaver.
    Unlike a single-file .scr, this app needs its whole folder (DLLs,
    resources) alongside the exe -- so it's installed under Program Files,
    and the registry SCRNSAVE.EXE value points at the exe there directly
    (it does not need to be named .scr or live in System32).

    Run as Administrator, from inside the extracted FlipClockSaver-win32-x64
    folder:
        .\install-screensaver.ps1
#>

$ErrorActionPreference = "Stop"

# --- Configuration -----------------------------------------------------
$TimeoutSeconds = 300   # 5 minutes of idle before the screensaver activates
$RequirePasswordOnResume = $true
$InstallDir = "$env:ProgramFiles\FlipClockSaver"
# ------------------------------------------------------------------------

$sourceDir = $PSScriptRoot
$sourceExe = Join-Path $sourceDir "FlipClockSaver.exe"

if (-not (Test-Path $sourceExe)) {
    Write-Error "Run this script from inside the FlipClockSaver-win32-x64 folder (next to FlipClockSaver.exe)."
    exit 1
}

Write-Host "Installing to $InstallDir ..."
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
Copy-Item -Path (Join-Path $sourceDir "*") -Destination $InstallDir -Recurse -Force

$destExe = Join-Path $InstallDir "FlipClockSaver.exe"

$regPath = "HKCU:\Control Panel\Desktop"
Set-ItemProperty -Path $regPath -Name "SCRNSAVE.EXE" -Value $destExe
Set-ItemProperty -Path $regPath -Name "ScreenSaveActive" -Value "1"
Set-ItemProperty -Path $regPath -Name "ScreenSaveTimeOut" -Value "$TimeoutSeconds"
Set-ItemProperty -Path $regPath -Name "ScreenSaverIsSecure" -Value $(if ($RequirePasswordOnResume) { "1" } else { "0" })

Write-Host ""
Write-Host "Installed. FlipClockSaver will activate after $($TimeoutSeconds / 60) minute(s) idle." -ForegroundColor Green
if ($RequirePasswordOnResume) {
    Write-Host "Password will be required to resume (secure lock behavior)." -ForegroundColor Green
}
Write-Host ""
Write-Host "Note: because this build won't appear in the 'Change screen saver'" -ForegroundColor Yellow
Write-Host "dropdown (that list only scans System32 for single .scr files)," -ForegroundColor Yellow
Write-Host "the registry values above are what actually control it -- it's" -ForegroundColor Yellow
Write-Host "fully active now without needing to open that dialog." -ForegroundColor Yellow
