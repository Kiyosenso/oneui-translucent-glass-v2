# Restore One UI Translucent Glass after a Spotify or Spicetify update
$ErrorActionPreference = "Stop"

Write-Host "Closing Spotify cleanly..."
Get-Process Spotify -ErrorAction SilentlyContinue | ForEach-Object { $_.CloseMainWindow() | Out-Null }
Start-Sleep -Milliseconds 1200
Stop-Process -Name Spotify -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

Write-Host "Updating Spicetify and re-applying backup..."
spicetify update
spicetify backup apply

Write-Host "Relaunching Spotify..."
$exe = Join-Path $env:APPDATA "Spotify\Spotify.exe"
if (Test-Path $exe) {
  Start-Process $exe
}
Write-Host "Done!"
