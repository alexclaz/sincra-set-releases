# Sincra Set installer for Windows (PowerShell).
#
#   irm https://raw.githubusercontent.com/alexclaz/sincra-set-releases/main/install.ps1 | iex
#
# Installs to %LOCALAPPDATA%\Programs\Sincra Set (the app and ffmpeg) and creates a Start Menu shortcut.
# No admin rights needed. Files downloaded this way carry no "Mark of the Web", so SmartScreen does not
# block the unsigned executable.
#
# Environment variables:
#   $env:SINCRA_SET_VERSION = "v0.1.0"   install a specific release instead of the latest
#   $env:SINCRA_SET_UNINSTALL = "1"      remove everything

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"   # Invoke-WebRequest is very slow with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = if ($env:SINCRA_SET_REPO) { $env:SINCRA_SET_REPO } else { "alexclaz/sincra-set-releases" }
$Dest = Join-Path $env:LOCALAPPDATA "Programs\Sincra Set"
$Shortcut = Join-Path ([Environment]::GetFolderPath("Programs")) "Sincra Set.lnk"

if ($env:SINCRA_SET_UNINSTALL -eq "1") {
    Get-Process sincra-set -ErrorAction SilentlyContinue | Stop-Process -Force
    if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
    if (Test-Path $Shortcut) { Remove-Item -Force $Shortcut }
    Write-Host "Sincra Set removed. (audio cache: $env:LOCALAPPDATA\sincra)"
    return
}

if (-not [Environment]::Is64BitOperatingSystem) { throw "Sincra Set requires 64-bit Windows." }

$Asset = "sincra-set-windows-x64.zip"
$Url = if ($env:SINCRA_SET_VERSION) { "https://github.com/$Repo/releases/download/$($env:SINCRA_SET_VERSION)/$Asset" }
       else { "https://github.com/$Repo/releases/latest/download/$Asset" }

$Tmp = Join-Path ([IO.Path]::GetTempPath()) ("sincra-set-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Force $Tmp | Out-Null
try {
    if ($env:SINCRA_SET_PACKAGE) {   # local zip (testing)
        Copy-Item $env:SINCRA_SET_PACKAGE (Join-Path $Tmp $Asset)
    } else {
        Write-Host "Downloading $Asset..."
        Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile (Join-Path $Tmp $Asset)
    }
    Get-Process sincra-set -ErrorAction SilentlyContinue | Stop-Process -Force
    if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
    New-Item -ItemType Directory -Force $Dest | Out-Null
    Expand-Archive -Path (Join-Path $Tmp $Asset) -DestinationPath $Dest -Force
    Get-ChildItem $Dest -Recurse | Unblock-File
} finally {
    Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}

$Exe = Join-Path $Dest "sincra-set.exe"
if (-not (Test-Path $Exe)) { throw "invalid package: $Exe not found" }

$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($Shortcut)
$lnk.TargetPath = $Exe
$lnk.WorkingDirectory = $Dest
$lnk.Description = "Multicam edit of DJ sets"
$lnk.Save()

Write-Host ""
Write-Host "Installed in $Dest" -ForegroundColor Green
Write-Host "  Open:       Start menu > Sincra Set"
Write-Host "  Uninstall:  `$env:SINCRA_SET_UNINSTALL=1; irm https://raw.githubusercontent.com/$Repo/main/install.ps1 | iex"
