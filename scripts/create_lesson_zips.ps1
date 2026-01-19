# PowerShell script to dynamically create zip files for all folders in examples directory
# Automatically discovers and zips all subdirectories

Write-Host "Creating lesson zip files..." -ForegroundColor Cyan
Write-Host ""

# Create lesson-zips directory if it doesn't exist
if (-not (Test-Path "lesson-zips")) {
    New-Item -ItemType Directory -Path "lesson-zips" | Out-Null
}

# Counter for created zips
$count = 0

# Get all directories in examples folder (recursively)
$folders = Get-ChildItem -Path "examples" -Directory -Recurse

foreach ($folder in $folders) {
    # Skip hidden folders (starting with .)
    if ($folder.Name -notlike ".*") {
        # Get relative path from examples folder
        $relativePath = $folder.FullName.Replace((Get-Location).Path + "\examples\", "")
        
        # Create sanitized zip name (replace spaces and backslashes with underscores)
        $zipName = $relativePath -replace "\\", "_" -replace " ", "_"
        
        Write-Host "Processing: $relativePath" -ForegroundColor Yellow
        
        try {
            # Create zip file
            $sourcePath = Join-Path $folder.FullName "*"
            $destPath = Join-Path "lesson-zips" "$zipName.zip"
            
            Compress-Archive -Path $sourcePath -DestinationPath $destPath -Force -ErrorAction Stop
            
            Write-Host "  Created $zipName.zip" -ForegroundColor Green
            $count++
        }
        catch {
            Write-Host "  Failed to create $zipName.zip" -ForegroundColor Red
        }
    }
}

Write-Host ""
Write-Host "Done! Created $count zip files in the lesson-zips folder." -ForegroundColor Green
Write-Host ""
