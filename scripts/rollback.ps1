<#
.SYNOPSIS
    Safe One-Click Rollback Script (Restores Original Windows 11 State)
.DESCRIPTION
    Stops Rainmeter, unregisters Nilesoft Shell (restoring stock Windows 11 context menu),
    removes autostart and Game Mode shortcuts, and restores your original wallpaper.
#>

$root = Split-Path -Parent $PSScriptRoot
Write-Host "=== Rolling Back Catppuccin Win11 Rice ===" -ForegroundColor Cyan

# 1. Stop Rainmeter
if (Get-Process -Name "Rainmeter" -ErrorAction SilentlyContinue) {
    Stop-Process -Name "Rainmeter" -Force -ErrorAction SilentlyContinue
    Write-Host "[Stopped] Rainmeter" -ForegroundColor Yellow
}

# 2. Unregister Nilesoft Shell (restores native Windows 11 context menu)
$nsExe = "C:\Program Files\Nilesoft Shell\shell.exe"
if (Test-Path $nsExe) {
    & $nsExe -unregister -silent | Out-Null
    Write-Host "[Restored] Default Windows 11 context menu" -ForegroundColor Yellow
}

# 3. Clean autostart & Game Mode shortcut
$startupDir   = [Environment]::GetFolderPath("Startup")
$startMenuDir = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
foreach ($sc in @(
    (Join-Path $startupDir "Rainmeter.lnk"),
    (Join-Path $startMenuDir "Game Mode (Catppuccin Rice).lnk")
)) {
    if (Test-Path $sc) {
        Remove-Item $sc -Force -ErrorAction SilentlyContinue
        Write-Host "[Removed] $sc" -ForegroundColor Yellow
    }
}

# 4. Restore original wallpaper if saved by install.ps1
$origWpFile = Join-Path $root "wallpapers\original-wallpaper.txt"
if (Test-Path $origWpFile) {
    $origWp = (Get-Content $origWpFile -Raw).Trim()
    if ($origWp -and (Test-Path $origWp)) {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RollbackWp {
    [DllImport("user32.dll", CharSet=CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
        [RollbackWp]::SystemParametersInfo(0x0014, 0, $origWp, 0x01 -bor 0x02) | Out-Null
        Write-Host "[Restored Wallpaper] $origWp" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "[Note] To revert Taskbar / Start Menu / Notification Center, open Windhawk and toggle off the mods." -ForegroundColor Magenta
Write-Host "=== Rollback Complete! ===" -ForegroundColor Green
