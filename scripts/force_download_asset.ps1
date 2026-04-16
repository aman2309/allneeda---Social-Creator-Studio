# PowerShell script to force download Figma assets (overwrites existing)
# Usage: .\scripts\force_download_asset.ps1 -FigmaUrl <url> -OutputPath <path> -AssetName <name>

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

# Delete existing file if it exists
if (Test-Path $OutputPath) {
    Write-Host "Removing existing file: $OutputPath" -ForegroundColor Yellow
    Remove-Item $OutputPath -Force
}

# Check parent directory
$parentDir = Split-Path -Parent $OutputPath
if (-not (Test-Path $parentDir)) {
    Write-Host "Creating directory: $parentDir" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
}

# Download asset
try {
    Write-Host "Downloading $AssetName from $FigmaUrl..." -ForegroundColor Cyan
    $response = Invoke-WebRequest -Uri $FigmaUrl -OutFile $OutputPath -ErrorAction Stop
    
    if (Test-Path $OutputPath) {
        $fileInfo = Get-Item $OutputPath
        Write-Host "Successfully downloaded: $OutputPath ($($fileInfo.Length) bytes)" -ForegroundColor Green
        
        # Check if file is suspiciously small (less than 1KB might be invalid)
        if ($fileInfo.Length -lt 1024) {
            Write-Host "WARNING: File is very small ($($fileInfo.Length) bytes). It might be corrupted or invalid." -ForegroundColor Yellow
        }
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

