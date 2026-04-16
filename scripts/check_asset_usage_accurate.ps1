# Script to accurately check if large assets are used in the codebase
$largeAssetsJson = Get-Content "large_assets.json" | ConvertFrom-Json
$unusedAssets = @()
$usedAssets = @()

Write-Host "`n=== Checking asset usage ===" -ForegroundColor Yellow

foreach ($asset in $largeAssetsJson) {
    $assetPath = $asset.Path
    $assetName = Split-Path -Leaf $assetPath
    $assetNameWithoutExt = [System.IO.Path]::GetFileNameWithoutExtension($assetName)
    
    # Search for references in Dart files using multiple patterns
    $searchPatterns = @(
        $assetPath,
        $assetName,
        $assetNameWithoutExt
    )
    
    $found = $false
    foreach ($pattern in $searchPatterns) {
        # Use Get-ChildItem and Select-String properly
        $dartFiles = Get-ChildItem -Path "lib" -Recurse -Filter "*.dart" -ErrorAction SilentlyContinue
        foreach ($file in $dartFiles) {
            $content = Get-Content $file.FullName -Raw -ErrorAction SilentlyContinue
            if ($content -and $content -match [regex]::Escape($pattern)) {
                $found = $true
                break
            }
        }
        if ($found) { break }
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
    $totalSizeMB = ($unusedAssets | Measure-Object -Property SizeMB -Sum).Sum
    Write-Host "Total size to be freed: $([math]::Round($totalSizeMB, 2)) MB" -ForegroundColor Cyan
    $unusedAssets | Format-Table -AutoSize
    
    # Export unused assets
    $unusedAssets | ConvertTo-Json | Out-File -FilePath "unused_large_assets.json" -Encoding UTF8
    Write-Host "`nUnused assets list saved to unused_large_assets.json" -ForegroundColor Green
}

return $unusedAssets
