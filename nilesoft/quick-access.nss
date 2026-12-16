// ============================================================================
// NILESOFT SHELL — QUICK ACCESS & DYNAMIC DESKTOP ICONS TOGGLE (0.0 MB RAM)
// Note: install.ps1 automatically replaces {{RICE_DIR}} with your clone path.
// If installing manually, replace {{RICE_DIR}} with your local repo folder.
// ============================================================================

// Hide redundant context-menu clutter
modify(mode=mode.multiple find="Git GUI|Git Bash|Open in Terminal|Open with Code|VSCode" vis=vis.remove)

// Dynamic Show / Hide Desktop Icons toggle (0.0 MB RAM, instant, no Explorer restart!)
$icons_hidden = reg.get('HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'HideIcons')
item(type='back' where=wnd.is_desktop pos='top' sep='after' title=if($icons_hidden==1, 'Show Desktop Icons', 'Hide Desktop Icons') image=icon.show_hidden_files cmd='powershell.exe' args='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{{RICE_DIR}}\scripts\toggle-desktop-icons.ps1"' window=hidden)

// Personal Quick Access Menu (Desktop Right-Click)
menu(type='back' where=wnd.is_desktop pos='top' title='Quick Access' image=\uE253)
{
	menu(title='Games (Auto Game Mode)' image=\uE7FC)
	{
		item(title='Counter-Strike 2' image=\uE7FC cmd='powershell.exe' args='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{{RICE_DIR}}\scripts\launch-game.ps1" -Target "steam://rungameid/730" -ProcessNames "cs2"' window=hidden)
		item(title='Deadlock' image=\uE7FC cmd='powershell.exe' args='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{{RICE_DIR}}\scripts\launch-game.ps1" -Target "steam://rungameid/1422450" -ProcessNames "deadlock"' window=hidden)
		item(title='PUBG: BATTLEGROUNDS' image=\uE7FC cmd='powershell.exe' args='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{{RICE_DIR}}\scripts\launch-game.ps1" -Target "steam://rungameid/578080" -ProcessNames "TslGame,ExecPubg"' window=hidden)
		item(title='Euro Truck Sim 2' image=\uE7FC cmd='powershell.exe' args='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{{RICE_DIR}}\scripts\launch-game.ps1" -Target "steam://rungameid/227300" -ProcessNames "eurotrucks2"' window=hidden)
	}
	menu(title='Folders' image=\uE838)
	{
		item(title='Downloads' image=\uE896 cmd=user.downloads)
		item(title='Documents' image=\uE8B7 cmd=user.documents)
		item(title='Pictures' image=\uEB9F cmd=user.pictures)
		item(title='Desktop' image=\uE7F4 cmd=user.desktop)
	}
	menu(title='Drives' image=\uEDA2)
	{
		item(title='Local Disk (C:\)' image=\uEDA2 cmd='C:\')
		item(title='Drive (D:\)' image=\uEDA2 cmd='D:\')
		item(title='Drive (E:\)' image=\uEDA2 cmd='E:\')
	}
	separator
	item(title='Toggle Game Mode' image=\uE7FC cmd='powershell.exe' args='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{{RICE_DIR}}\scripts\toggle-game-mode.ps1"' window=hidden)
}
