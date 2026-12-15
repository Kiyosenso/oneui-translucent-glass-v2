# One-click installer for One UI Translucent Glass (Windows PowerShell)
# Silently installs or updates official Spicetify CLI, Marketplace, Adblocker, Lyssna Lyrics, and the theme.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$spotifyExe = Join-Path $env:APPDATA "Spotify\Spotify.exe"
if (-not (Test-Path $spotifyExe)) {
  Write-Host "Spotify desktop client was not found at $spotifyExe." -ForegroundColor Yellow
  Write-Host "Please install Spotify from https://www.spotify.com/download/windows/ (not Microsoft Store) and re-run."
  exit 1
}

$spicetifyFolder = Join-Path $env:LOCALAPPDATA "spicetify"
$spicetifyExe = Join-Path $spicetifyFolder "spicetify.exe"

function Resolve-SpicetifyExe {
  $cmd = Get-Command spicetify -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($cmd) { return $cmd.Source }
  if (Test-Path $spicetifyExe) { return $spicetifyExe }
  return $null
}

$resolvedExe = Resolve-SpicetifyExe
if (-not $resolvedExe) {
  Write-Host "Spicetify CLI not found. Installing latest official Spicetify release..." -ForegroundColor Cyan
  $arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    "AMD64" { "x64" }
    "ARM64" { "arm64" }
    default { "x32" }
  }
  $latest = Invoke-RestMethod -Uri "https://api.github.com/repos/spicetify/cli/releases/latest"
  $ver = ($latest.tag_name -replace '^v', '')
  $zipPath = Join-Path ([IO.Path]::GetTempPath()) "spicetify-$ver.zip"
  $zipUrl = "https://github.com/spicetify/cli/releases/download/v$ver/spicetify-$ver-windows-$arch.zip"

  Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing
  New-Item -ItemType Directory -Force -Path $spicetifyFolder | Out-Null
  Expand-Archive -Path $zipPath -DestinationPath $spicetifyFolder -Force
  Remove-Item -Path $zipPath -Force -ErrorAction SilentlyContinue

  $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if ($userPath -notlike "*$spicetifyFolder*") {
    $newUserPath = if ($userPath) { "$userPath;$spicetifyFolder" } else { $spicetifyFolder }
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
  }
  if (($env:Path -split ';') -notcontains $spicetifyFolder) {
    $env:Path = "$spicetifyFolder;$env:Path"
  }
  $resolvedExe = $spicetifyExe
  Write-Host "Spicetify v$ver installed!" -ForegroundColor Green
} else {
  Write-Host "Spicetify CLI found at $resolvedExe. Checking for updates..." -ForegroundColor Cyan
  & $resolvedExe update
}

Write-Host "Closing Spotify cleanly before patching..." -ForegroundColor Cyan
Get-Process Spotify -ErrorAction SilentlyContinue | ForEach-Object { $_.CloseMainWindow() | Out-Null }
Start-Sleep -Milliseconds 1000
Stop-Process -Name Spotify -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

# Ensure Spicetify config & backup exist before configuring
& $resolvedExe -v | Out-Null
$backupFile = Join-Path $env:APPDATA "spicetify\Backup\xpui.spa"
if (-not (Test-Path $backupFile)) {
  Write-Host "Creating initial Spotify backup..." -ForegroundColor Cyan
  & $resolvedExe backup
}

# Install Spicetify Marketplace
Write-Host "Installing Spicetify Marketplace..." -ForegroundColor Cyan
$marketplaceDir = Join-Path $env:APPDATA "spicetify\CustomApps\marketplace"
$mpRelease = Invoke-RestMethod -Uri "https://api.github.com/repos/spicetify/marketplace/releases/latest"
$mpAsset = $mpRelease.assets | Where-Object { $_.name -like "*.zip" } | Select-Object -First 1
$mpZip = Join-Path ([IO.Path]::GetTempPath()) "spicetify-marketplace.zip"
$mpExtract = Join-Path ([IO.Path]::GetTempPath()) "spicetify-marketplace-extract"
Invoke-WebRequest -Uri $mpAsset.browser_download_url -OutFile $mpZip -UseBasicParsing
if (Test-Path $mpExtract) { Remove-Item -Recurse -Force $mpExtract }
Expand-Archive -Path $mpZip -DestinationPath $mpExtract -Force
if (Test-Path $marketplaceDir) { Remove-Item -Recurse -Force $marketplaceDir }
New-Item -ItemType Directory -Force -Path $marketplaceDir | Out-Null
$innerDir = Get-ChildItem -Path $mpExtract -Directory | Select-Object -First 1
$sourceDir = if ($innerDir -and -not (Test-Path (Join-Path $mpExtract "manifest.json"))) { $innerDir.FullName } else { $mpExtract }
Copy-Item -Path (Join-Path $sourceDir "*") -Destination $marketplaceDir -Recurse -Force
Remove-Item -Path $mpZip, $mpExtract -Recurse -Force -ErrorAction SilentlyContinue

# Install Extensions (Adblocker + Lyssna Lyrics)
Write-Host "Installing Adblocker and Lyssna Lyrics..." -ForegroundColor Cyan
$extDir = Join-Path $env:APPDATA "spicetify\Extensions"
New-Item -ItemType Directory -Force -Path $extDir | Out-Null

Invoke-WebRequest -Uri "https://raw.githubusercontent.com/rxri/spicetify-extensions/main/adblock/adblock.js" -OutFile (Join-Path $extDir "adblock.js") -UseBasicParsing

$lyssnaRelease = Invoke-RestMethod -Uri "https://api.github.com/repos/LyssnaHQ/lyssna-lyrics/releases/latest"
$lyssnaAsset = $lyssnaRelease.assets | Where-Object { $_.name -like "*.mjs" } | Select-Object -First 1
Invoke-WebRequest -Uri $lyssnaAsset.browser_download_url -OutFile (Join-Path $extDir "lyssna-lyrics.mjs") -UseBasicParsing

# Download One UI Translucent Glass theme
Write-Host "Downloading One UI Translucent Glass..." -ForegroundColor Cyan
$themeDir = Join-Path $env:APPDATA "spicetify\Themes\OneUI-Glass"
New-Item -ItemType Directory -Force -Path $themeDir | Out-Null

$base = "https://raw.githubusercontent.com/Kiyosenso/oneui-translucent-glass-v2/main"
foreach ($file in @("user.css", "color.ini", "theme.js")) {
  Invoke-WebRequest -Uri "$base/$file" -OutFile (Join-Path $themeDir $file) -UseBasicParsing
}

Write-Host "Applying One UI Translucent Glass, Marketplace, Adblocker, and Lyssna..." -ForegroundColor Cyan
& $resolvedExe config current_theme OneUI-Glass color_scheme OneUI-Glass inject_css 1 replace_colors 1 inject_theme_js 1
& $resolvedExe config custom_apps marketplace
& $resolvedExe config extensions adblock.js lyssna-lyrics.mjs
& $resolvedExe apply
if ($LASTEXITCODE -ne 0) {
  & $resolvedExe backup apply
}

Write-Host "Launching Spotify..." -ForegroundColor Green
Start-Process $spotifyExe
Write-Host "Done! One UI Translucent Glass, Marketplace, Adblocker, and Lyssna are installed." -ForegroundColor Green
