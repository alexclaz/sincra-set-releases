# Sincra Studio installer for Windows (PowerShell).
#
#   irm https://sincrastudio.com/install.ps1 | iex
#
# Installs to %LOCALAPPDATA%\Programs\Sincra Studio (the app and ffmpeg) and creates a Start Menu shortcut.
# No admin rights needed. Files downloaded this way carry no "Mark of the Web", so SmartScreen does not
# block the unsigned executable.
#
# Environment variables:
#   $env:SINCRA_STUDIO_VERSION = "v0.2.0"   install a specific release instead of the latest
#   $env:SINCRA_STUDIO_UNINSTALL = "1"      remove everything

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"   # Invoke-WebRequest is very slow with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = if ($env:SINCRA_STUDIO_REPO) { $env:SINCRA_STUDIO_REPO } else { "alexclaz/sincra-set-releases" }
$Dest = Join-Path $env:LOCALAPPDATA "Programs\Sincra Studio"
$Shortcut = Join-Path ([Environment]::GetFolderPath("Programs")) "Sincra Studio.lnk"

if ($env:SINCRA_STUDIO_UNINSTALL -eq "1") {
    Get-Process sincra-studio -ErrorAction SilentlyContinue | Stop-Process -Force
    if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
    if (Test-Path $Shortcut) { Remove-Item -Force $Shortcut }
    Write-Host "Sincra Studio removed. (audio cache: $env:LOCALAPPDATA\sincra)"
    return
}

if (-not [Environment]::Is64BitOperatingSystem) { throw "Sincra Studio requires 64-bit Windows." }

$Asset = "sincra-studio-windows-x64.zip"
$Url = if ($env:SINCRA_STUDIO_VERSION) { "https://github.com/$Repo/releases/download/$($env:SINCRA_STUDIO_VERSION)/$Asset" }
       else { "https://github.com/$Repo/releases/latest/download/$Asset" }

$Tmp = Join-Path ([IO.Path]::GetTempPath()) ("sincra-studio-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Force $Tmp | Out-Null
try {
    if ($env:SINCRA_STUDIO_PACKAGE) {   # local zip (testing)
        Copy-Item $env:SINCRA_STUDIO_PACKAGE (Join-Path $Tmp $Asset)
    } else {
        Write-Host "Downloading $Asset..."
        Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile (Join-Path $Tmp $Asset)
    }
    # unpack first, so a failure below never leaves a half-removed app
    $New = Join-Path $Tmp "app"
    Expand-Archive -Path (Join-Path $Tmp $Asset) -DestinationPath $New -Force
    if (-not (Test-Path (Join-Path $New "sincra-studio.exe"))) { throw "invalid package" }
    # close the app and wait until Windows lets go of its files
    $running = @(Get-Process sincra-studio -ErrorAction SilentlyContinue)
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $Dest | Out-Null
    foreach ($try in 1..20) {
        try {
            Copy-Item -Path (Join-Path $New "*") -Destination $Dest -Recurse -Force -ErrorAction Stop
            break
        } catch {
            if ($try -eq 20) { throw }
            Start-Sleep -Milliseconds 500
        }
    }
    Get-ChildItem $Dest -Recurse | Unblock-File
} finally {
    Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}

$Exe = Join-Path $Dest "sincra-studio.exe"
if (-not (Test-Path $Exe)) { throw "invalid package: $Exe not found" }

$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($Shortcut)
$lnk.TargetPath = $Exe
$lnk.WorkingDirectory = $Dest
$lnk.Description = "Multicam edit of DJ sets"
$lnk.Save()

Write-Host ""
Write-Host "Installed in $Dest" -ForegroundColor Green
Write-Host "  Open:       Start menu > Sincra Studio"
Write-Host "  Uninstall:  `$env:SINCRA_STUDIO_UNINSTALL=1; irm https://sincrastudio.com/install.ps1 | iex"
