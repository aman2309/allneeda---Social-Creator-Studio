# PowerShell script to check and download Figma assets
# This script prevents downloading assets that already exist
# Usage: .\scripts\check_and_download_asset.ps1 -FigmaUrl <url> -OutputPath <path> -AssetName <name>

param(
    [Parameter(Mandatory=$true)]
    [string]$FigmaUrl,
    
    [Parameter(Mandatory=$true)]
    [string]$OutputPath,
    
    [Parameter(Mandatory=$true)]
    [string]$AssetName
)

# Normalize paths
$OutputPath = $OutputPath -replace '/', '\'

# Check if asset already exists
if (Test-Path $OutputPath) {
    $fileInfo = Get-Item $OutputPath
    Write-Host "Asset already exists: $OutputPath ($($fileInfo.Length) bytes) - Skipping download" -ForegroundColor Green
    Write-Host "  Asset: $AssetName" -ForegroundColor Gray
    return
}

# Check parent directory
$parentDir = Split-Path -Parent $OutputPath
if (-not (Test-Path $parentDir)) {
    Write-Host "Creating directory: $parentDir" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
}

# Download asset
try {
    Write-Host "Downloading $AssetName..." -ForegroundColor Cyan
    $response = Invoke-WebRequest -Uri $FigmaUrl -OutFile $OutputPath -ErrorAction Stop
    
    if (Test-Path $OutputPath) {
        $fileInfo = Get-Item $OutputPath
        Write-Host "Successfully downloaded: $OutputPath ($($fileInfo.Length) bytes)" -ForegroundColor Green
    } else {
        Write-Host "Download failed: File not found after download" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "Error downloading asset: $_" -ForegroundColor Red
    if (Test-Path $OutputPath) {
        Remove-Item $OutputPath -Force
    }
    exit 1
}

