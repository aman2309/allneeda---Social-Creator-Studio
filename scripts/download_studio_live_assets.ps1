# Batch download Allneeda Studio Live tab assets from Figma
# Usage:
#   Option 1 - With JSON config (paste URLs from get_design_context):
#     Edit scripts/studio_live_asset_urls.json with your URLs, then:
#     .\scripts\download_studio_live_assets.ps1
#
#   Option 2 - With direct -AssetUrls:
#     .\scripts\download_studio_live_assets.ps1 -AssetUrls @{
#       "live_as_letter_a" = "https://..."
#       "live_as_letter_s" = "https://..."
#       ...
#     }

param(
    [hashtable]$AssetUrls = @{},
    [string]$ConfigPath = ""
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$outputDir = Join-Path $projectRoot "assets\images\social\studio"

# Load URLs from config if not passed
if (-not $ConfigPath) { $ConfigPath = Join-Path $scriptDir "studio_live_asset_urls.json" }
if ((Test-Path $ConfigPath) -and ($AssetUrls.Count -eq 0)) {
    $json = Get-Content $ConfigPath -Raw | ConvertFrom-Json
    $json.PSObject.Properties | ForEach-Object {
        if ($_.Value -and $_.Value.ToString().Trim()) { $AssetUrls[$_.Name] = $_.Value }
    }
}

$assets = @(
    @{ Name = "live_as_letter_a"; Path = "live_as_letter_a.png" }
    @{ Name = "live_as_letter_s"; Path = "live_as_letter_s.png" }
    @{ Name = "live_creator_1"; Path = "live_creator_1.png" }
    @{ Name = "live_creator_2"; Path = "live_creator_2.png" }
    @{ Name = "live_creator_3"; Path = "live_creator_3.png" }
    @{ Name = "live_creator_4"; Path = "live_creator_4.png" }
    @{ Name = "live_creator_5"; Path = "live_creator_5.png" }
    @{ Name = "live_creator_6"; Path = "live_creator_6.png" }
)

# Ensure output directory exists
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

$downloaded = 0
$skipped = 0

foreach ($asset in $assets) {
    $outputPath = Join-Path $outputDir $asset.Path
    if (Test-Path $outputPath) {
        Write-Host "Skipping (exists): $($asset.Path)" -ForegroundColor Yellow
        $skipped++
        continue
    }

    $url = $null
    if ($AssetUrls.ContainsKey($asset.Name)) {
        $url = $AssetUrls[$asset.Name]
    }

    if ($url) {
        try {
            Write-Host "Downloading $($asset.Name)..." -ForegroundColor Green
            Invoke-WebRequest -Uri $url -OutFile $outputPath -UseBasicParsing
            Write-Host "  -> $outputPath" -ForegroundColor Green
            $downloaded++
        } catch {
            Write-Host "  Error: $_" -ForegroundColor Red
        }
    } else {
        Write-Host "No URL for $($asset.Name) - add to -AssetUrls or run get_design_context on Figma node 89-38362" -ForegroundColor DarkYellow
    }
}

Write-Host "`nDone: $downloaded downloaded, $skipped skipped (already exist)" -ForegroundColor Cyan
Write-Host "To get URLs: Use Figma MCP get_design_context on node 89-38362, then pass -AssetUrls @{ `"live_as_letter_a`" = `"<url>`"; ... }" -ForegroundColor DarkGray
