$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = (Get-Location).Path
$watcher.IncludeSubdirectories = $true
$watcher.EnableRaisingEvents = $true

Write-Host "Watching $($watcher.Path) for dev branch changes... Press Ctrl+C to stop." -ForegroundColor Cyan

while ($true) {
    $result = $watcher.WaitForChanged([System.IO.WatcherChangeTypes]::All, 2000)
    if (-not $result.TimedOut -and $result.Name -notlike ".git*") {
        Start-Sleep -Seconds 5
        $branch = (git rev-parse --abbrev-ref HEAD).Trim()
        $status = git status --porcelain
        if ($branch -eq "dev" -and $status) {
            git add -A
            git commit -m "Auto-update dev $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
            git push origin dev
            Write-Host "Synced to origin/dev at $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Green
        }
    }
}
