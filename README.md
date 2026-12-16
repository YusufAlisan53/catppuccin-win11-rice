<div align="center">

# Catppuccin Mocha — Ultra-Light Windows 11 Rice

**Sleek, distraction-free Windows 11 desktop built for zero bloat, maximum screen space, and gaming performance.**

![RAM](https://img.shields.io/badge/Idle_RAM-~22.6_MB-89b4fa?style=flat-square&logoColor=1e1e2e)
![CPU](https://img.shields.io/badge/Idle_CPU-0.04%25-94e2d5?style=flat-square&logoColor=1e1e2e)
![GPU](https://img.shields.io/badge/Idle_GPU-0.06%25-a6e3a1?style=flat-square&logoColor=1e1e2e)
![Game Mode](https://img.shields.io/badge/Game_Mode-~3.6_MB-fab387?style=flat-square&logoColor=1e1e2e)
![Reversible](https://img.shields.io/badge/Rollback-100%25_Safe-cba6f7?style=flat-square&logoColor=1e1e2e)

[Overview](#overview) · [Resource Usage](#resource-usage) · [Quick Install](#quick-install) · [Customize](#customize) · [Rollback](#rollback) · [Technical Details](#technical-details) · **[🇹🇷 Türkçe Rehber](#-türkçe-rehber)**

</div>

![Desktop Preview](assets/preview.png)

---

## Overview

- **Ultra-lightweight:** No Electron docks, no WebView2 widgets, no live video wallpapers.
- **Zero screen cropping:** Thin floating taskbar pills and desktop-layer widgets that stay out of your way.
- **Auto Game Mode:** Games launched from the **VAULT** Command Center (or right-click menu) automatically stop Rainmeter and restore everything when you exit. Manual toggle anytime with **`Ctrl + Alt + G`**.
- **100% Safe & Reversible:** Zero system file patches (`uxtheme`, etc.). One script restores stock Windows 11.

---

## Resource Usage

Measured live over a 16-second window on Windows 11 (Ryzen 7 5800H · RTX 3060 · 16 GB RAM · Dual Monitor):

| Component | Private RAM | Idle CPU | Idle GPU | What It Does |
|---|---:|---:|---:|---|
| **[Windhawk](https://windhawk.net/)** (6 mods) | `3.63 MB` | `0.0000%` | `0.0000%` | Floating `#1e1e2e` taskbar pills, `#89b4fa` active border, translucent Start & Quick Settings, scroll volume |
| **[Rainmeter](https://www.rainmeter.net/)** (5 skins) | `18.93 MB` | `0.0363%` | `0.0608%` | Hero Clock, Now Playing pill, Google Calendar, Glass Command Center (`C:/D:/E:` live bars), Game Mode pill |
| **[Nilesoft Shell](https://nilesoft.org/)** | `0.00 MB` | `0.0000%` | `0.0000%` | Translucent Catppuccin context menu + instant Show/Hide Desktop Icons toggle |
| **Wallpapers** | `0.00 MB` | `0.0000%` | `0.0000%` | Static dual-monitor Catppuccin Mocha wallpapers |
| **Total (Desktop Mode)** | **`~22.56 MB`** | **`0.0363%`** | **`0.0608%`** | Full desktop experience |
| **Total (Game Mode)** | **`~3.63 MB`** | **`0.0000%`** | **`0.0000%`** | Rainmeter stopped (`Ctrl + Alt + G`) |

---

## Quick Install

### 1. Clone & Install Prerequisites
```powershell
git clone https://github.com/YusufAlisan53/catppuccin-win11-rice.git
cd catppuccin-win11-rice
```
- **Apps:** Run `.\scripts\install.ps1 -InstallApps` in Step 2 (or `winget install Rainmeter.Rainmeter RamenSoftware.Windhawk Nilesoft.Shell`).
- **Font:** Install **[Inter & Inter Display](https://rsms.me/inter/)** (`.ttf` for all users).
- **Media Pill Plugin (optional):** Put 64-bit `MediaPlayer.dll` from [i2002/RainmeterMediaPlayer](https://github.com/i2002/RainmeterMediaPlayer/releases) into `%APPDATA%\Rainmeter\Plugins\`.

### 2. Run the Automated Installer
Open **PowerShell as Administrator** inside the repo folder:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\install.ps1
```
*(Add `-InstallApps` to auto-install the 3 apps via `winget`, or `-SkipWallpaper` to keep your wallpaper.)*

### 3. Paste Windhawk Configs
Open **Windhawk**, install these 6 mods, and paste each JSON under **Advanced → Mod settings**:

| Mod Name | Config |
|---|---|
| `Windows 11 Taskbar Styler` | [`01-taskbar-styler.json`](windhawk/01-taskbar-styler.json) |
| `Taskbar height and icon size` | [`02-taskbar-height-icon-size.json`](windhawk/02-taskbar-height-icon-size.json) |
| `Taskbar Labels for Windows 11` | [`03-taskbar-labels.json`](windhawk/03-taskbar-labels.json) |
| `Windows 11 Start Menu Styler` | [`04-start-menu-styler.json`](windhawk/04-start-menu-styler.json) |
| `Windows 11 Notification Center Styler` | [`05-notification-center-styler.json`](windhawk/05-notification-center-styler.json) |
| `Taskbar Volume Control` | [`06-taskbar-volume-control.json`](windhawk/06-taskbar-volume-control.json) |

---

## Customize

- **Projects, Folders, Games & Drives:** Edit one file — `%USERPROFILE%\Documents\Rainmeter\Skins\CatppuccinMocha\@Resources\user-config.inc` — then right-click **VAULT** → **Refresh skin**.
- **Google Calendar:** Click the calendar widget on your desktop → paste your Google Calendar **Secret iCal (`.ics`)** URL(s) into `secrets\gcal_url.txt` → save and click `↻`. Supports multiple calendars & recurring events (`RRULE`).
- **Game Mode:** Click the top-right **GAME** pill or press **`Ctrl + Alt + G`** anytime.

---

## Rollback

Return cleanly to default Windows 11 anytime:
```powershell
.\scripts\rollback.ps1
```
Then toggle off the mods inside Windhawk.

---

## Technical Details

<details>
<summary><b>Architecture, Palette, Repository Layout & Power-User Notes (Click to expand)</b></summary>

- **Catppuccin Mocha Palette:** Base `#1e1e2e` · Surface `#313244` · Text `#cdd6f4` · Subtext `#a6adc8` · Blue `#89b4fa` · Mauve `#cba6f7` · Teal `#94e2d5` · Peach `#fab387`.
- **Zero-RAM Context Menu Toggle:** [`scripts/toggle-desktop-icons.ps1`](scripts/toggle-desktop-icons.ps1) sends Win32 `WM_COMMAND` (`0x0111` / `0x7402`) directly to `SHELLDLL_DefView` — hides/shows desktop icons instantly without restarting `explorer.exe`.
- **Zero-Resident Calendar Parser:** [`scripts/sync-gcal.ps1`](scripts/sync-gcal.ps1) runs briefly every 15 min via Rainmeter `RunCommand`, merges multiple `.ics` feeds with `DAILY`/`WEEKLY`/`MONTHLY` `RRULE` + `EXDATE` expansion, and writes UTF-16 LE cache for crisp Unicode rendering.
- **Native Media Sync:** `NowPlayingPill` uses `MediaPlayer.dll` (Windows 11 GSMTC) with `IfConditionMode=1`, working seamlessly with Spotify, Spotifast, YouTube Music, and browsers.
- **1440p / 4K / Dual Monitor:** Default layout targets a `1920x1080` primary screen (40px margin, 960px spine). On other resolutions, right-click any skin → *Settings → Draggable* to reposition. Apply [`wallpapers/secondary-twilight-lake.jpg`](wallpapers/secondary-twilight-lake.jpg) to Monitor 2 via Windows Personalization.

```text
catppuccin-win11-rice/
├── assets/preview.png
├── wallpapers/                # Primary & secondary Catppuccin Mocha wallpapers
├── windhawk/                  # 6 ready-to-paste Windhawk mod JSONs
├── rainmeter/CatppuccinMocha/ # @Resources (theme + user-config) + 5 skins
├── nilesoft/                  # shell.nss, theme.nss, quick-access.nss
├── scripts/                   # install, rollback, toggle-game-mode, launch-game, sync-gcal, toggle-desktop-icons
└── secrets/gcal_url.example.txt
```

</details>

---

## 🇹🇷 Türkçe Rehber

**Sıfır ağırlık, maksimum ekran alanı ve oyun dostu performans** için tasarlanmış **Catppuccin Mocha** Windows 11 masaüstü kurulumu.

- **Gerçek Kaynak Tüketimi:** Masaüstü modunda toplam **`~22.56 MB` RAM · `%0.0363` CPU · `%0.0608` GPU**. Oyun Modunda (`Ctrl + Alt + G`) **`~3.63 MB` RAM · `%0.0000` CPU · `%0.0000` GPU**.
- **Otomatik Oyun Modu:** Sol üstteki **VAULT** menüsünden (veya sağ tık menüsünden) oyun açıldığında Rainmeter otomatik kapanır, oyundan çıkınca widget'lar kendiliğinden geri gelir.
- **%100 Güvenli & Geri Alınabilir:** Hiçbir sistem dosyası yamalanmaz; tek script ile orijinal Windows 11'e dönülebilir.

### 3 Adımda Kurulum

1. **Repoyu indir ve fontu kur:**
   ```powershell
   git clone https://github.com/YusufAlisan53/catppuccin-win11-rice.git
   cd catppuccin-win11-rice
   ```
   - **[Inter & Inter Display](https://rsms.me/inter/)** fontlarını indirip kur.
   - *(Opsiyonel — üstteki şarkı çubuğu için)* [i2002/RainmeterMediaPlayer](https://github.com/i2002/RainmeterMediaPlayer/releases) sayfasından 64-bit `MediaPlayer.dll` dosyasını `%APPDATA%\Rainmeter\Plugins\` klasörüne at.

2. **Otomatik kurulum betiğini çalıştır (Yönetici PowerShell):**
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   .\scripts\install.ps1 -InstallApps
   ```
   *(Rainmeter, Windhawk ve Nilesoft Shell zaten kuruluysa `-InstallApps` yazmana gerek yok; duvar kağıdını korumak istersen `-SkipWallpaper` ekle.)*

3. **Windhawk ayarlarını yapıştır:**
   Windhawk'ı aç, yukarıdaki tabloda yer alan 6 modu yükle ve [`windhawk/`](windhawk/) klasöründeki JSON dosyalarını her modun **Advanced → Mod settings** kısmına yapıştır.

### Kişiselleştirme & Geri Alma

- **Klasör, Oyun ve Diskleri Değiştirme:** `%USERPROFILE%\Documents\Rainmeter\Skins\CatppuccinMocha\@Resources\user-config.inc` dosyasını düzenle → **VAULT** butonuna sağ tıklayıp **Refresh skin** de.
- **Google Takvim:** Masaüstündeki takvim alanına tıkla → Google Takvim'den aldığın **iCal biçiminde gizli adres (`.ics`)** linkini `secrets\gcal_url.txt` içine yapıştırıp kaydet → `↻` ikonuna bas.
- **Oyun Modu:** Sağ üstteki **GAME** hapına tıkla veya **`Ctrl + Alt + G`** bas.
- **Tek Tıkla Sıfırlama:** `.\scripts\rollback.ps1` çalıştır, ardından Windhawk'tan modları kapat.

<div align="right">

[⬆️ Back to Top](#catppuccin-mocha--ultra-light-windows-11-rice) · [MIT License](LICENSE)

</div>
