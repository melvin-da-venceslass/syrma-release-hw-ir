# SYRMA_HW_Tester uninstaller
# Usage (Administrator PowerShell):
#   irm https://releases.mviis.in/syrma-release-hw-ir/uninstall | iex

$ErrorActionPreference = 'Stop'

$AppName    = 'SYRMA_HW_Tester'
$InstallDir = "C:\$AppName"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Red
    return
}

Write-Host "Uninstalling $AppName ..." -ForegroundColor Cyan

# Stop the app if running
Get-Process -Name $AppName -ErrorAction SilentlyContinue | Stop-Process -Force

# Remove shortcuts
@(
    (Join-Path ([Environment]::GetFolderPath('CommonDesktopDirectory')) "$AppName.lnk"),
    (Join-Path ([Environment]::GetFolderPath('CommonPrograms'))         "$AppName.lnk")
) | ForEach-Object { if (Test-Path $_) { Remove-Item $_ -Force } }

# Remove from system PATH
$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
$newPath = ($machinePath -split ';' | Where-Object { $_ -and $_ -ne $InstallDir }) -join ';'
if ($newPath -ne $machinePath) {
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'Machine')
}

# Remove install folder (includes config.ini)
if (Test-Path $InstallDir) { Remove-Item $InstallDir -Recurse -Force }

Write-Host "$AppName uninstalled." -ForegroundColor Green
