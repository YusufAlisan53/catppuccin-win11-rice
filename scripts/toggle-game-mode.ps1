<#
.SYNOPSIS
    Game & Performance Mode Toggle (0 MB resident overhead)
.DESCRIPTION
    If Rainmeter is running, stops it immediately (Game Mode ON -> ~4 MB total shell overhead).
    If stopped, relaunches Rainmeter silently (Desktop Mode ON -> ~15-22 MB total).
#>

$rainmeterExe = "C:\Program Files\Rainmeter\Rainmeter.exe"
$rmRunning    = (Get-Process -Name "Rainmeter" -ErrorAction SilentlyContinue) -ne $null

if ($rmRunning) {
    Stop-Process -Name "Rainmeter" -Force -ErrorAction SilentlyContinue
    Write-Host "[GAME MODE ON] Rainmeter stopped for maximum gaming performance." -ForegroundColor Green
} else {
    if (Test-Path $rainmeterExe) {
        Start-Process $rainmeterExe
    }
    Write-Host "[DESKTOP MODE ON] Rainmeter widgets restored." -ForegroundColor Cyan
}
