# Run in your project folder (next to the .spec) after building.
# Produces release\ with the 3 files to upload to a GitHub Release.

$ErrorActionPreference = 'Stop'
$AppName = 'SYRMA_HW_Tester'

# 1. Build (uncomment if you want this script to build too)
# pyinstaller --clean --noconfirm "$AppName.spec"

# 2. Check dist contents
foreach ($f in "dist\$AppName.exe", "dist\config.ini") {
    if (-not (Test-Path $f)) { throw "Missing $f" }
}

# 3. Zip exe + config.ini (files at the zip root, no folder)
New-Item -ItemType Directory -Force -Path release | Out-Null
Compress-Archive -Path "dist\$AppName.exe", "dist\config.ini" `
                 -DestinationPath "release\$AppName.zip" -Force

# 4. Copy installer scripts next to the zip
Copy-Item install.ps1, uninstall.ps1 release\ -Force

Write-Host "Upload these to your GitHub Release:" -ForegroundColor Green
Get-ChildItem release | ForEach-Object { "  $($_.Name)" }
