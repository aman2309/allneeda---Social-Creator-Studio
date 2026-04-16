# Script to find assets > 1MB and check if they're used
$assetsDir = "assets"
$largeFiles = @()

# Find all files > 1MB in assets directory
Get-ChildItem -Path $assetsDir -Recurse -File | ForEach-Object {
    if ($_.Length -gt 1048576) {  # 1MB = 1048576 bytes
        $sizeMB = [math]::Round($_.Length / 1048576, 2)
        $relativePath = $_.FullName.Replace((Get-Location).Path + "\", "").Replace("\", "/")
        $largeFiles += [PSCustomObject]@{
            Path = $relativePath
            SizeMB = $sizeMB
            FullPath = $_.FullName
        }
    }
}

# Output results
Write-Host "`n=== Assets larger than 1MB ===" -ForegroundColor Yellow
if ($largeFiles.Count -eq 0) {
    Write-Host "No assets found larger than 1MB" -ForegroundColor Green
} else {
    $largeFiles | Format-Table -AutoSize
    Write-Host "`nTotal files: $($largeFiles.Count)" -ForegroundColor Cyan
    
    # Export to file for further processing
    $largeFiles | ConvertTo-Json | Out-File -FilePath "large_assets.json" -Encoding UTF8
    Write-Host "`nResults saved to large_assets.json" -ForegroundColor Green
}

return $largeFiles
