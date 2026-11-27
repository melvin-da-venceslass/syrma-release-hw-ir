# SYRMA_HW_Tester installer
# Usage (Administrator PowerShell):
#   irm https://releases.mviis.in/syrma-release-hw-ir/releases/latest | iex

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ---- EDIT THESE -------------------------------------------------------------
$BaseUrl = 'https://releases.mviis.in'   # your domain (GitHub Pages)
# -----------------------------------------------------------------------------

$AppName     = 'SYRMA_HW_Tester'
$ExeName     = "$AppName.exe"
$InstallDir  = "C:\$AppName"
$DownloadUrl = "$BaseUrl/syrma-release-hw-ir/releases/latest/$AppName.zip"

# ---- Require admin (C:\ folder + system PATH + all-users shortcuts) ---------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Red
    return
}

Write-Host "Installing $AppName to $InstallDir ..." -ForegroundColor Cyan

# ---- Stop the app if it is running (so the .exe can be replaced) ------------
Get-Process -Name $AppName -ErrorAction SilentlyContinue | Stop-Process -Force

# ---- Download and extract to a temp folder -----------------------------------
$tmpZip = Join-Path $env:TEMP "$AppName.zip"
$tmpDir = Join-Path $env:TEMP "$AppName-extract"
if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force }

Write-Host "Downloading Packages..."
try {
    Write-Progress -Activity "Downloading $AppName" -Status "Downloading package..." -PercentComplete 0
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $tmpZip -UseBasicParsing
}
finally {
    Write-Progress -Activity "Downloading $AppName" -Completed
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
Remove-Item $tmpZip, $tmpDir -Recurse -Force

# Let normal users edit config.ini without admin
icacls $InstallDir /grant "*S-1-5-32-545:(OI)(CI)M" | Out-Null   # BUILTIN\Users = Modify

# ---- Add to system PATH -------------------------------------------------------
$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
if (($machinePath -split ';') -notcontains $InstallDir) {
    [Environment]::SetEnvironmentVariable('Path', "$machinePath;$InstallDir", 'Machine')
    Write-Host "Added $InstallDir to system PATH."
}
$env:Path += ";$InstallDir"

# ---- Shortcuts (all users): Desktop + Start Menu ------------------------------
$exePath = Join-Path $InstallDir $ExeName
$shell   = New-Object -ComObject WScript.Shell
$links   = @(
    (Join-Path ([Environment]::GetFolderPath('CommonDesktopDirectory')) "$AppName.lnk"),
    (Join-Path ([Environment]::GetFolderPath('CommonPrograms'))         "$AppName.lnk")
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
Write-Host "  Uninstall: irm $BaseUrl/syrma-release-hw-ir/uninstall | iex"
