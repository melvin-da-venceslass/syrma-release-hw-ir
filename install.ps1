# SYRMA_HW_Tester installer
# Usage:
#   .\install.ps1

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ---- EDIT THESE -------------------------------------------------------------
$BaseUrl = 'https://releases.mviis.in'   # your domain (GitHub Pages)
# -----------------------------------------------------------------------------

$AppName     = 'SYRMA_HW_Tester'
$ExeName     = "$AppName.exe"
$InstallDir  = Join-Path ([Environment]::GetFolderPath('MyDocuments')) $AppName
$DownloadUrl = "$BaseUrl/syrma-release-hw-ir/releases/latest/$AppName.zip"

Write-Host "Installing $AppName to $InstallDir ..." -ForegroundColor Cyan

# ---- Stop the app if it is running (so the .exe can be replaced) ------------
Get-Process -Name $AppName -ErrorAction SilentlyContinue | Stop-Process -Force

# ---- Download and extract to a temp folder -----------------------------------
$tmpZip = Join-Path $env:TEMP "$AppName.zip"
$tmpDir = Join-Path $env:TEMP "$AppName-extract"
if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force }

$localZip = Join-Path $PSScriptRoot "syrma-release-hw-ir\releases\latest\$AppName.zip"
if (Test-Path $localZip) {
    Write-Host "Using local release package..."
    Copy-Item $localZip $tmpZip -Force
} else {
    Write-Host "Downloading Packages..."
    try {
        Write-Progress -Activity "Downloading $AppName" -Status "Downloading package..." -PercentComplete 0
        Invoke-WebRequest -Uri $DownloadUrl -OutFile $tmpZip -UseBasicParsing
    }
    finally {
        Write-Progress -Activity "Downloading $AppName" -Completed
    }
}
Expand-Archive -Path $tmpZip -DestinationPath $tmpDir -Force

if (-not (Test-Path (Join-Path $tmpDir $ExeName))) {
    throw "$ExeName not found in the downloaded zip. Zip the files themselves, not the dist folder."
}

# ---- Copy files: always update the exe, keep an existing config.ini ---------
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Copy-Item (Join-Path $tmpDir $ExeName) $InstallDir -Force

$cfgTarget = Join-Path $InstallDir 'config.ini'
if (Test-Path $cfgTarget) {
    Write-Host "Existing config.ini kept."
} else {
    Copy-Item (Join-Path $tmpDir 'config.ini') $InstallDir
    Write-Host "config.ini installed."
}

Get-ChildItem $InstallDir -File | Unblock-File
Remove-Item $tmpZip -Force -ErrorAction SilentlyContinue
Remove-Item $tmpDir -Recurse -Force -ErrorAction SilentlyContinue

# ---- Add to user PATH --------------------------------------------------------
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($userPath -split ';') -notcontains $InstallDir) {
    $newUserPath = (@($userPath -split ';' | Where-Object { $_ }) + $InstallDir) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newUserPath, 'User')
    Write-Host "Added $InstallDir to user PATH."
}
$env:Path += ";$InstallDir"

# ---- Shortcuts (current user): Desktop + Start Menu --------------------------
$exePath = Join-Path $InstallDir $ExeName
$shell   = New-Object -ComObject WScript.Shell
$startMenuPrograms = Join-Path ([Environment]::GetFolderPath('StartMenu')) 'Programs'
$links   = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) "$AppName.lnk"),
    (Join-Path $startMenuPrograms "$AppName.lnk")
)
foreach ($lnk in $links) {
    $s = $shell.CreateShortcut($lnk)
    $s.TargetPath       = $exePath
    $s.WorkingDirectory = $InstallDir      # so the app finds config.ini
    $s.IconLocation     = $exePath
    $s.Save()
}

Write-Host ""
Write-Host "$AppName installed successfully." -ForegroundColor Green
Write-Host "  Folder   : $InstallDir"
Write-Host "  Run      : $AppName   (in a new terminal), or use the Desktop / Start Menu shortcut"
Write-Host "  Uninstall: .\uninstall.ps1"
