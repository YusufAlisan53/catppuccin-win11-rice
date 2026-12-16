<#
.SYNOPSIS
    Smart Game Launcher — Auto Game Mode on launch, auto-restore on exit
.DESCRIPTION
    1) Starts the target game (Steam URI or direct .exe).
    2) Stops Rainmeter immediately for zero widget overhead during gameplay.
    3) Waits up to 90s for the game process to appear, then idles at 0% CPU until exit.
    4) Automatically relaunches Rainmeter as soon as the game closes.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$Target,

    [Parameter(Mandatory=$true)]
    [string]$ProcessNames,

    [string]$WorkDir = ""
)

$ErrorActionPreference = "SilentlyContinue"
$rainmeterExe = "C:\Program Files\Rainmeter\Rainmeter.exe"
$watchList = $ProcessNames -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ }

if ($WorkDir -and (Test-Path $WorkDir)) {
    Start-Process -FilePath $Target -WorkingDirectory $WorkDir
} else {
    Start-Process $Target
}

Start-Sleep -Milliseconds 350
Stop-Process -Name "Rainmeter" -Force -ErrorAction SilentlyContinue

$gameStarted = $false
for ($i = 0; $i -lt 45; $i++) {
    Start-Sleep -Seconds 2
    foreach ($pName in $watchList) {
        if (Get-Process -Name $pName -ErrorAction SilentlyContinue) {
            $gameStarted = $true
            break
        }
    }
    if ($gameStarted) { break }
}

if ($gameStarted) {
    while ($true) {
        Start-Sleep -Seconds 5
        $stillRunning = $false
        foreach ($pName in $watchList) {
            if (Get-Process -Name $pName -ErrorAction SilentlyContinue) {
                $stillRunning = $true
                break
            }
        }
        if (-not $stillRunning) { break }
    }
    Start-Sleep -Seconds 2
}

if (-not (Get-Process -Name "Rainmeter" -ErrorAction SilentlyContinue)) {
    if (Test-Path $rainmeterExe) {
        Start-Process $rainmeterExe
    }
}
