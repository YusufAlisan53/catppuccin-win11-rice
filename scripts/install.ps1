<#
.SYNOPSIS
    Catppuccin Mocha Windows 11 Rice — Automated Safe Installer
.DESCRIPTION
    Sets up Rainmeter skins, Game Mode shortcut (Ctrl+Alt+G), Nilesoft Shell theme &
    Quick Access menu, Google Calendar sync scaffolding, and Catppuccin wallpaper.
    Creates backups so scripts\rollback.ps1 can cleanly undo everything.
.EXAMPLE
    .\scripts\install.ps1
    .\scripts\install.ps1 -InstallApps
    .\scripts\install.ps1 -SkipWallpaper
#>

param(
    [switch]$InstallApps,
    [switch]$SkipWallpaper
)

$ErrorActionPreference = "Continue"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$IsAdmin  = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "  Catppuccin Mocha Windows 11 Rice — Installer" -ForegroundColor Cyan
Write-Host "  Repo: $RepoRoot" -ForegroundColor DarkGray
Write-Host "=====================================================" -ForegroundColor Cyan

# 1. Optional: Install core apps via winget
if ($InstallApps) {
    Write-Host "`n[1/6] Installing Rainmeter, Windhawk, and Nilesoft Shell via winget..." -ForegroundColor Yellow
    foreach ($pkg in @("Rainmeter.Rainmeter", "RamenSoftware.Windhawk", "Nilesoft.Shell")) {
        winget install --id $pkg --accept-source-agreements --accept-package-agreements
    }
} else {
    Write-Host "`n[1/6] Skipping winget installs (run with -InstallApps to auto-install apps)." -ForegroundColor DarkGray
}

# 2. Backup current wallpaper & optionally apply Catppuccin Mocha wallpaper
Write-Host "`n[2/6] Wallpaper setup..." -ForegroundColor Yellow
$curWp = (Get-ItemProperty "HKCU:\Control Panel\Desktop" -Name WallPaper -ErrorAction SilentlyContinue).WallPaper
$origWpFile = Join-Path $RepoRoot "wallpapers\original-wallpaper.txt"
if ($curWp -and -not (Test-Path $origWpFile)) {
    Set-Content -Path $origWpFile -Value $curWp -Encoding UTF8
    Write-Host "  Saved original wallpaper path for rollback: $curWp" -ForegroundColor DarkGray
}
if (-not $SkipWallpaper) {
    $targetWp = Join-Path $RepoRoot "wallpapers\primary-catppuccin-mocha.jpg"
    if (Test-Path $targetWp) {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RiceWallpaper {
    [DllImport("user32.dll", CharSet=CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
        [RiceWallpaper]::SystemParametersInfo(0x0014, 0, $targetWp, 0x01 -bor 0x02) | Out-Null
        Write-Host "  Applied primary Catppuccin Mocha wallpaper." -ForegroundColor Green
    }
}

# 3. Install Rainmeter Skins (UTF-16 LE for crisp Segoe Fluent Icons & Unicode)
Write-Host "`n[3/6] Installing Rainmeter skins (CatppuccinMocha)..." -ForegroundColor Yellow
$rmSkinsDest = Join-Path $env:USERPROFILE "Documents\Rainmeter\Skins\CatppuccinMocha"
$rmSkinsSrc  = Join-Path $RepoRoot "rainmeter\CatppuccinMocha"

Stop-Process -Name "Rainmeter" -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

Get-ChildItem -Path $rmSkinsSrc -Recurse -File | ForEach-Object {
    $rel  = $_.FullName.Substring($rmSkinsSrc.Length).TrimStart("\")
    $dest = Join-Path $rmSkinsDest $rel
    New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force | Out-Null
    $content = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::UTF8)
    if ($_.Name -eq "user-config.inc") {
        $content = $content -replace "RiceDir=.*", "RiceDir=$RepoRoot"
    }
    [System.IO.File]::WriteAllText($dest, $content, [System.Text.Encoding]::Unicode)
}
Write-Host "  Installed skins to: $rmSkinsDest" -ForegroundColor Green

# Prepare Google Calendar secrets template & initial cache
$gcalUrlFile = Join-Path $RepoRoot "secrets\gcal_url.txt"
$gcalExample = Join-Path $RepoRoot "secrets\gcal_url.example.txt"
if (-not (Test-Path $gcalUrlFile) -and (Test-Path $gcalExample)) {
    Copy-Item $gcalExample $gcalUrlFile
}
& powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File (Join-Path $RepoRoot "scripts\sync-gcal.ps1")

# Configure Rainmeter.ini with symmetrical 1080p grid positions (with backup)
$rmAppDir = Join-Path $env:APPDATA "Rainmeter"
$rmIni    = Join-Path $rmAppDir "Rainmeter.ini"
New-Item -ItemType Directory -Path $rmAppDir -Force | Out-Null
if (Test-Path $rmIni) {
    Copy-Item $rmIni "$rmIni.bak" -Force
}

$layoutBlock = @"
[Rainmeter]
Logging=0
SkinPath=$env:USERPROFILE\Documents\Rainmeter\Skins\

[CatppuccinMocha\CommandCenter]
Active=1
WindowX=40
WindowY=24
Draggable=0
SnapEdges=0
KeepOnScreen=1
ClickThrough=0
LoadOrder=1

[CatppuccinMocha\NowPlayingPill]
Active=1
WindowX=800
WindowY=24
Draggable=0
SnapEdges=0
KeepOnScreen=1
ClickThrough=0
LoadOrder=0

[CatppuccinMocha\Clock]
Active=1
WindowX=740
WindowY=72
Draggable=0
SnapEdges=0
KeepOnScreen=1
ClickThrough=0
LoadOrder=0

[CatppuccinMocha\GameModePill]
Active=1
WindowX=1784
WindowY=24
Draggable=0
SnapEdges=0
KeepOnScreen=1
ClickThrough=0
LoadOrder=0

[CatppuccinMocha\GoogleCalendar]
Active=1
WindowX=1580
WindowY=74
Draggable=0
SnapEdges=0
KeepOnScreen=1
ClickThrough=0
LoadOrder=0
"@
[System.IO.File]::WriteAllText($rmIni, $layoutBlock, [System.Text.Encoding]::Unicode)
Write-Host "  Configured Rainmeter layout (backup saved to Rainmeter.ini.bak)." -ForegroundColor Green

# 4. Install Nilesoft Shell theme & Quick Access menu
Write-Host "`n[4/6] Configuring Nilesoft Shell..." -ForegroundColor Yellow
$nsDir = "C:\Program Files\Nilesoft Shell"
if (Test-Path $nsDir) {
    if ($IsAdmin) {
        $nsBackup = Join-Path $RepoRoot "backups\nilesoft-original"
        if (-not (Test-Path $nsBackup)) {
            New-Item -ItemType Directory -Path $nsBackup -Force | Out-Null
            Copy-Item (Join-Path $nsDir "shell.nss") $nsBackup -ErrorAction SilentlyContinue
            Copy-Item (Join-Path $nsDir "imports\theme.nss") $nsBackup -ErrorAction SilentlyContinue
        }
        Copy-Item (Join-Path $RepoRoot "nilesoft\shell.nss") (Join-Path $nsDir "shell.nss") -Force
        Copy-Item (Join-Path $RepoRoot "nilesoft\theme.nss") (Join-Path $nsDir "imports\theme.nss") -Force
        $qaContent = [System.IO.File]::ReadAllText((Join-Path $RepoRoot "nilesoft\quick-access.nss"), [System.Text.Encoding]::UTF8)
        $qaContent = $qaContent.Replace("{{RICE_DIR}}", $RepoRoot)
        [System.IO.File]::WriteAllText((Join-Path $nsDir "imports\quick-access.nss"), $qaContent, [System.Text.Encoding]::UTF8)
        & (Join-Path $nsDir "shell.exe") -register -restart -silent | Out-Null
        Write-Host "  Applied Catppuccin Mocha context menu & Quick Access." -ForegroundColor Green
    } else {
        Write-Host "  [Skipped] Re-run PowerShell as Administrator to write into '$nsDir'." -ForegroundColor Magenta
    }
} else {
    Write-Host "  [Not Installed] Install Nilesoft Shell first (winget install Nilesoft.Shell)." -ForegroundColor DarkGray
}

# 5. Create Autostart & Ctrl + Alt + G Game Mode Shortcut
Write-Host "`n[5/6] Creating Game Mode hotkey (Ctrl+Alt+G) & Rainmeter autostart..." -ForegroundColor Yellow
$wsh = New-Object -ComObject WScript.Shell
$rmExe = "C:\Program Files\Rainmeter\Rainmeter.exe"
if (Test-Path $rmExe) {
    $scStart = $wsh.CreateShortcut((Join-Path ([Environment]::GetFolderPath("Startup")) "Rainmeter.lnk"))
    $scStart.TargetPath = $rmExe
    $scStart.Save()
}
$scGame = $wsh.CreateShortcut("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Game Mode (Catppuccin Rice).lnk")
$scGame.TargetPath = "powershell.exe"
$scGame.Arguments  = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$RepoRoot\scripts\toggle-game-mode.ps1`""
$scGame.Hotkey     = "CTRL+ALT+G"
$scGame.WindowStyle = 7
$scGame.Save()
Write-Host "  Global Game Mode hotkey ready: Ctrl + Alt + G" -ForegroundColor Green

# 6. Launch Rainmeter
Write-Host "`n[6/6] Launching Rainmeter..." -ForegroundColor Yellow
if (Test-Path $rmExe) {
    Start-Process $rmExe
    Write-Host "  Rainmeter started!" -ForegroundColor Green
} else {
    Write-Host "  [Not Installed] Install Rainmeter first (winget install Rainmeter.Rainmeter)." -ForegroundColor DarkGray
}

Write-Host "`n=====================================================" -ForegroundColor Cyan
Write-Host "  Almost done! 2 quick manual steps (see README.md):" -ForegroundColor Cyan
Write-Host "  1. Install the 'Inter' font (https://rsms.me/inter/)" -ForegroundColor White
Write-Host "  2. Open Windhawk -> install the 6 mods & paste JSONs from .\windhawk\" -ForegroundColor White
Write-Host "  3. (Optional) Drop MediaPlayer.dll into Rainmeter Plugins for NowPlaying" -ForegroundColor White
Write-Host "=====================================================" -ForegroundColor Cyan
