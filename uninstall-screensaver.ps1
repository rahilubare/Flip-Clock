#Requires -RunAsAdministrator
<#
    Removes FlipClockSaver as the active screensaver and deletes the
    installed copy from Program Files.
#>

$ErrorActionPreference = "Stop"
$InstallDir = "$env:ProgramFiles\FlipClockSaver"

$regPath = "HKCU:\Control Panel\Desktop"
Set-ItemProperty -Path $regPath -Name "ScreenSaveActive" -Value "0"
Remove-ItemProperty -Path $regPath -Name "SCRNSAVE.EXE" -ErrorAction SilentlyContinue

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
    Write-Host "Removed $InstallDir"
}

Write-Host "FlipClockSaver screensaver uninstalled." -ForegroundColor Green
