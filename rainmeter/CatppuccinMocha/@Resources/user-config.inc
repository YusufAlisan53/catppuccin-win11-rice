; ============================================================================
; USER CONFIGURATION (Edit this ONE file to personalize your Command Center!)
; ----------------------------------------------------------------------------
; install.ps1 automatically sets RiceDir to your local clone folder.
; You can freely customize project shortcuts, folders, games, and drives below.
; ============================================================================

[Variables]
; Path to your cloned repository (auto-configured by scripts\install.ps1)
RiceDir=%USERPROFILE%\catppuccin-win11-rice

; --- Projects Card (Top-Left) ---
Proj1Name=Project Alpha
Proj1Path=%USERPROFILE%\Documents

Proj2Name=Portfolio
Proj2Path=%USERPROFILE%\Documents

Proj3Name=Side Project
Proj3Path=%USERPROFILE%\Desktop

Proj4Name=Notes & Docs
Proj4Path=%USERPROFILE%\Documents

; --- Folders Card (Bottom-Left) ---
Dir1Name=Obsidian Vault
Dir1Path=%USERPROFILE%\Documents

Dir2Name=Downloads
Dir2Path=%USERPROFILE%\Downloads

Dir3Name=Workspace
Dir3Path=%USERPROFILE%\Documents

Dir4Name=Notebook
Dir4Path=%USERPROFILE%\Documents

Dir5Name=Wallpapers
Dir5Path=%USERPROFILE%\Pictures

; --- Games Card (Top-Right — Launches with Auto Game Mode!) ---
; Steam App IDs use steam://rungameid/<ID>. ProcessNames = exe name without .exe
Game1Name=Counter-Strike 2
Game1Target=steam://rungameid/730
Game1Proc=cs2

Game2Name=Deadlock
Game2Target=steam://rungameid/1422450
Game2Proc=deadlock

Game3Name=PUBG: BATTLEGROUNDS
Game3Target=steam://rungameid/578080
Game3Proc=TslGame,ExecPubg

Game4Name=Euro Truck Sim 2
Game4Target=steam://rungameid/227300
Game4Proc=eurotrucks2

Game5Name=Steam Library
Game5Target=steam://open/games
Game5Proc=steam

; --- Quick Access Card (Bottom-Right) ---
Quick1Name=Discord
Quick1Path=%LOCALAPPDATA%\Discord\Update.exe --processStart Discord.exe

Quick2Name=Screenshots
Quick2Path=%USERPROFILE%\Pictures\Screenshots

; --- Live Disk Space Cards (Bottom Row) ---
; Change D: or E: to match your drives (if you only have C:, repeat C: or hide unused cards)
Drive1=C:
Drive2=D:
Drive3=E:
