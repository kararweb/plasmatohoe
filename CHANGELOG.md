# Changelog

## 2.6.2 — 2026-12-14

### Fixed
- **plasmashell crash while checking the desktop:** a panel keeps the screen it
  was made for after that screen is unplugged (here the internal display). In
  Plasma 6.8, reading the config-backed `floating`, `lengthMode` or `offset` of
  such a panel dereferences an invalid `KConfigGroup` and segfaults
  plasmashell; every `xmactahoe doctor` run therefore restarted the desktop and
  the menu bar vanished for a moment. `kde-desktop-repair` now skips panels
  whose screen is gone, both while checking and while repairing.
- **Same guard elsewhere:** `xmactahoe-sync-variant`, `xmactahoe-panels
  magnify` and the Flex Hub control list no longer walk panels of an absent
  screen either.

## 2.6.1 — 2026-12-14

### Fixed
- **`xmactahoe chrome`:** the helper relaunched a hard-coded `google-chrome`
  command. Arch/AUR installs only `google-chrome-stable`, so Chrome stayed
  closed after switching to GTK mode. The launcher now accepts either binary
  and reports a clear error when neither is installed.

### Verified
- **Global menu audit:** Chrome 159 (native Wayland via
  `org_kde_kwin_appmenu`), LibreOffice, GTK3 apps (Meld, DBeaver, Xournal++,
  nvidia-settings, CachyOS Hello), Qt/KDE apps (Kate, Konsole), KeePassXC,
  KiCad and VS Code all export their menus to the KDE panel. GTK4 apps such as
  Shelly and Java/Swing applications cannot export a menu because they do not
  implement the protocol; no configuration change is needed for the rest.

## 2.6.0 — 2026-12-14

### Added
- **VS Code (Electron) global menu:** `xmactahoe-globalmenu` now configures
  VS Code, VSCodium and Cursor for KDE's global menu. It writes
  `window.titleBarStyle: "native"` and `window.menuStyle: "inherit"` to the
  user settings (JSONC-safe; only those two keys change) and adds
  `--ozone-platform=x11` to `code-flags.conf` / `codium-flags.conf` /
  `cursor-flags.conf`. `--check`, `xmactahoe doctor` and `uninstall.sh` cover
  the new state.

### Fixed
- **VS Code global menu on Wayland:** Electron only registers its Linux menu
  through the X11 AppMenu registrar. On native Wayland the export lands on
  window id 1, so kded cannot set `_KDE_NET_WM_APPMENU_SERVICE_NAME`, and the
  custom title bar keeps the menu in HTML without passing anything to Electron.
  A native title bar plus XWayland restores the panel menu.

## 2.5.0 — 2026-12-13

### Added
- `xmactahoe refresh` command and `xmactahoe-refresh` helper: restarts the open
  Qt/Kvantum windows (Konsole, Dolphin, Kate, ...) after a light/dark switch.
  A "↻" button in the menu bar and the `Alt+Shift+R` shortcut run it, so the
  variant switch reaches windows that are already open.
- `xmactahoe qt-reload on|off|status`: refreshes those windows automatically on
  every **manual** `xmactahoe light/dark` switch. The automatic appearance
  timer never does it, so it cannot close running work.
- `xmactahoe doctor` checks the helper and its button; `install.sh` adds both;
  `uninstall.sh` removes them.

### Fixed
- **Variant switch and Qt windows:** Kvantum is a QStyle plugin, so a running
  process cannot re-read it (KGlobalSettings no longer exists in KF6, and even
  `kvantummanager --set` cannot reach open windows — verified). The old
  `notifyChange` signal code in `xmactahoe-sync-variant` did nothing and is
  replaced by the refresh helper: the Qt window palette, menu bar included,
  now matches the variant without asking the user to close applications first.
- **Menu bar button:** the panel JavaScript used double quotes, which gdbus
  splits into separate arguments (KWin then reports a syntax error); single
  quotes only now.

## 2.4.2 — 2026-12-13

### Added
- `xmactahoe-globalmenu` helper: applies the Firefox/Thunderbird DBusMenu
  preferences, enables `appmenu-gtk-module` in the GTK3 settings and installs
  KiCad XWayland launchers (`--check`, `--install`).
- `xmactahoe-thunderbird`: ports the MacTahoe userChrome theme to Thunderbird
  and applies it to every native/Flatpak profile.
- `extra/thunderbird/`: the Thunderbird theme source, including the light-mode
  contrast fix.
- `xmactahoe thunderbird` and `xmactahoe globalmenu` commands; the doctor and
  the updater call them too.

### Fixed
- **Firefox/Thunderbird global menu:** `libdbusmenu-glib`/`libdbusmenu-gtk3`
  are installed when missing and the `widget.gtk.global-menu.*` prefs are
  written to every profile, so the menu bar reaches KDE's top panel on Wayland.
- **KiCad global menu:** wxWidgets windows have no Wayland application id;
  wrappers and user-level desktop entries run KiCad on XWayland so the menu is
  exported.
- **Transparent wxWidgets windows:** the theme's transparent content container
  made KiCad's menu/tool/status bars see through. `config/gtk-3.0/gtk.css`
  (`window > *`) applies the theme background in both variants and
  `xmactahoe-sync-variant` re-applies it after a light/dark switch.
- **Thunderbird light-mode contrast:** fixed white text is replaced with the
  `--gnome-*` variables, keeping menus and tabs readable.
- **Uninstall:** removes the Thunderbird theme, global-menu prefs, GTK3 rule and
  KiCad launchers, restoring any pre-install files from `.xmactahoe.bak`.

## 2.4.1 — 2025-12-08

### Added
- Menu-bar **CPU/GPU temperature** readout restored in the system monitor
  (`cpu/all/averageTemperature`, `gpu/gpu0/temperature`).
- New `xmactahoe-menubar` helper (`--check` / repair) and a matching
  `xmactahoe doctor` check.
- Public project documentation: Turkish and English README, credits, license,
  screenshots.

### Fixed
- The system tray no longer gets a **second Flex Hub icon**: the
  `X-Plasma-NotificationArea` hint was removed from its metadata and the
  duplicate tray child is cleaned up.
- Tray `extraItems` / `hiddenItems` are restored, so battery, Bluetooth,
  brightness, volume, network and media icons stay hidden behind Flex Hub.
- Flex Hub's working 10-card layout is back in the look-and-feel template.
- Portable paths: the panel template and developer tools use `$HOME` instead of
  a hard-coded home directory.
- The installer no longer overwrites the user's keyboard shortcuts, window
  rules, KWin state or panel geometry.
- Root detection: the installer refuses to run as root and `--root` uses sudo
  for the system-wide steps.

## 2.4.0 — 2025-12-08

- Initial packaged snapshot: offline installer, uninstaller, local patches,
  prebuilt KWin 6.8.4 rounded-corners effect, notification history fix,
  variant sync, multi-screen panels, Plymouth and greeter themes.
