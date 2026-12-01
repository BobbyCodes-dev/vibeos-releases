# VibeOS standalone VibeTool installer.
# Usage:  irm https://raw.githubusercontent.com/BobbyCodes-dev/vibeos-releases/main/install.ps1 | iex
#
# Downloads the latest VibeTool.exe and launches it. VibeTool self-elevates
# (requireAdministrator manifest) so Windows will prompt for UAC on launch.

$ErrorActionPreference = 'Stop'
$base    = 'https://raw.githubusercontent.com/BobbyCodes-dev/vibeos-releases/main'
$destDir = Join-Path $env:LOCALAPPDATA 'VibeOS'
$dest    = Join-Path $destDir 'VibeTool.exe'
$tempDest = Join-Path $destDir "VibeTool_download.tmp"

Write-Host 'VibeOS - installing VibeTool...' -ForegroundColor Magenta
New-Item -ItemType Directory -Force -Path $destDir | Out-Null

# Resolve the current build + hash from the update manifest.
try {
    $ver = Invoke-RestMethod -Uri "$base/version.json" -Headers @{ 'Cache-Control' = 'no-cache' }
    $url = $ver.url
    $sha = $ver.sha256
} catch {
    throw "Could not reach the VibeOS update manifest at $base/version.json. Check your connection and retry."
}
if (-not $url) { throw "Update manifest did not contain a download URL." }

Write-Host "Downloading $url" -ForegroundColor Cyan
Invoke-WebRequest -Uri $url -OutFile $tempDest

if (-not $sha) { Remove-Item $tempDest -Force -ErrorAction SilentlyContinue; throw 'Update manifest has no SHA-256. Aborted.' }
if ($sha) {
    $actual = (Get-FileHash -Path $tempDest -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $sha.ToLower()) {
        Remove-Item $tempDest -Force -ErrorAction SilentlyContinue
        throw "Checksum mismatch (expected $sha, got $actual). Aborted."
    }
    Write-Host 'Checksum verified.' -ForegroundColor Green
}

# Stop any running VibeTool instances to prevent file locks
$procs = Get-Process -Name 'VibeTool' -ErrorAction SilentlyContinue
if ($procs) {
    Write-Host 'Closing running VibeTool instance...' -ForegroundColor Yellow
    $procs | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500
}

# Move verified payload into place
Move-Item -LiteralPath $tempDest -Destination $dest -Force

Write-Host 'Launching VibeTool (approve the UAC prompt)...' -ForegroundColor Magenta
Start-Process -FilePath $dest

