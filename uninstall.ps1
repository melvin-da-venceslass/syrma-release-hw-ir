# SYRMA_HW_Tester uninstaller
# Usage:
#   .\uninstall.ps1

$ErrorActionPreference = 'Stop'

$AppName    = 'SYRMA_HW_Tester'
$InstallDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) $AppName

Write-Host "Uninstalling $AppName ..." -ForegroundColor Cyan

# Stop the app if running
Get-Process -Name $AppName -ErrorAction SilentlyContinue | Stop-Process -Force

# Remove shortcuts
@(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) "$AppName.lnk"),
    (Join-Path (Join-Path ([Environment]::GetFolderPath('StartMenu')) 'Programs') "$AppName.lnk")
) | ForEach-Object { if (Test-Path $_) { Remove-Item $_ -Force } }

# Remove from user PATH
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$newPath = ($userPath -split ';' | Where-Object { $_ -and $_ -ne $InstallDir }) -join ';'
if ($newPath -ne $userPath) {
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
}

# Remove install folder (includes config.ini)
if (Test-Path $InstallDir) { Remove-Item $InstallDir -Recurse -Force }

Write-Host "$AppName uninstalled." -ForegroundColor Green
