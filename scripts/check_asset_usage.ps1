# Script to check if large assets are used in the codebase
$largeAssetsJson = Get-Content "large_assets.json" | ConvertFrom-Json
$unusedAssets = @()
$usedAssets = @()

Write-Host "`n=== Checking asset usage ===" -ForegroundColor Yellow

foreach ($asset in $largeAssetsJson) {
    $assetPath = $asset.Path
    $assetName = Split-Path -Leaf $assetPath
    $assetNameWithoutExt = [System.IO.Path]::GetFileNameWithoutExtension($assetName)
    
    # Search for references in Dart files
    $searchPatterns = @(
        $assetPath,
        $assetName,
        $assetNameWithoutExt,
        $assetPath.Replace("/", "\"),
        $assetPath.Replace("assets/", "")
    )
    
    $found = $false
    foreach ($pattern in $searchPatterns) {
        # Search in lib directory (Dart files)
        $results = Select-String -Path "lib\**\*.dart" -Pattern [regex]::Escape($pattern) -ErrorAction SilentlyContinue
        if ($results) {
            $found = $true
            break
        }
    }
    
    if ($found) {
        $usedAssets += $asset
        Write-Host "[USED] $assetPath" -ForegroundColor Green
    } else {
        $unusedAssets += $asset
        Write-Host "[UNUSED] $assetPath ($($asset.SizeMB) MB)" -ForegroundColor Red
    }
}

Write-Host "`n=== Summary ===" -ForegroundColor Cyan
Write-Host "Total large assets: $($largeAssetsJson.Count)" -ForegroundColor White
Write-Host "Used: $($usedAssets.Count)" -ForegroundColor Green
Write-Host "Unused: $($unusedAssets.Count)" -ForegroundColor Red

if ($unusedAssets.Count -gt 0) {
    Write-Host "`n=== Unused Assets (can be removed) ===" -ForegroundColor Yellow
    $unusedAssets | Format-Table -AutoSize
    
    # Export unused assets
    $unusedAssets | ConvertTo-Json | Out-File -FilePath "unused_large_assets.json" -Encoding UTF8
    Write-Host "`nUnused assets list saved to unused_large_assets.json" -ForegroundColor Green
}

return $unusedAssets
