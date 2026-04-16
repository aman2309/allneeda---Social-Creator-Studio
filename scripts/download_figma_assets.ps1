# PowerShell script to download Figma assets
# Usage: .\scripts\download_figma_assets.ps1

param(
    [string]$AssetUrl,
    [string]$OutputPath,
    [string]$AssetName
)

# Check if asset already exists
if (Test-Path $OutputPath) {
    Write-Host "Asset already exists: $OutputPath - Skipping download" -ForegroundColor Yellow
    return
}

# Create directory if it doesn't exist
$directory = Split-Path -Parent $OutputPath
if (-not (Test-Path $directory)) {
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
}

# Download asset
try {
    Write-Host "Downloading $AssetName..." -ForegroundColor Green
    Invoke-WebRequest -Uri $AssetUrl -OutFile $OutputPath
    Write-Host "Successfully downloaded: $OutputPath" -ForegroundColor Green
} catch {
    Write-Host "Error downloading asset: $_" -ForegroundColor Red
    exit 1
}

