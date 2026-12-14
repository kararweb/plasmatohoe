# PlasmaTahoe

**A macOS Tahoe-style desktop for KDE Plasma 6, installed with one command.**

A macOS menu bar, dock, rounded windows, synchronized light/dark themes,
macOS-like notifications and the Flex Hub control center — packaged as an
offline installer. Developed and tested on Arch / CachyOS with Plasma 6.8.

[Türkçe README](README.md)

![Dark theme](docs/preview-dark.jpg)
![Light theme](docs/preview-light.jpg)

---

## What is this?

This repository is a **curated installer and patch set** built on top of the
[XMacTahoe](https://github.com/chapdel/XMacTahoe) theme. It does not just ship a
color scheme: it turns Plasma into a consistent, maintainable macOS-like
desktop and fixes the rough edges found in daily use.

- Theme files, icons, cursors, fonts, wallpapers and the Kvantum theme are
  bundled — **no internet connection is needed during installation**.
- An `xmactahoe` command manages variant switching, repair, backup and removal.
- `doctor` checks the installation and `--fix` repairs what it can.

---

## Features

### Look and layout
- macOS-style **top menu bar**: global menu, window title, system tray,
  clock and an optional Notification Center.
- **Dock** with auto-hide, application indicators, magnification and
  multi-monitor support.
- **Rounded corners** (KWin effect), macOS-like shadows and window buttons
  (red/yellow/green on the left).
- One-command **light/dark switching** across Plasma, Kvantum, GTK 2/3/4,
  icons, cursors, Konsole, Kate, Dolphin and the OpenCode TUI.
- `goldengate` preset, Liquid Glass / frosted modes and accent color selection.

### Notifications
- Notification popups appear **top-right** for about 5 seconds.
- The **Notification Center keeps history** after a popup disappears.
- Single dismiss and **clear all** work; unread dots are tracked.
- The Notification Center can replace the clock in the menu bar.

### Flex Hub and menu-bar extras
- **Flex Hub** control center: weather, media, volume, brightness, system cards
  and custom control buttons.
- **CPU/GPU temperature readout** in the menu bar (KSystemStats sensors).
- The tray icons Flex Hub replaces — **battery, Bluetooth, brightness, volume,
  network and media** — are hidden; no duplicate Flex Hub icon appears.

### System and maintenance
- A menu bar and dock for every screen, cloned/pruned automatically when
  monitors are plugged in.
- KWin screen-memory and dock-attention scripts.
- `xmactahoe doctor [--fix]`: checks the theme, panels, notifications, effects
  and shortcuts.
- `xmactahoe-patches` restores local fixes after `xmactahoe update`.
- The installer backs up the previous configuration; `xmactahoe restore` returns
  to it.
- Optional Plymouth boot theme and Plasma Login Manager greeter theme.

---

## Requirements

- **Arch Linux / CachyOS** (primary target)
- KDE Plasma **6.8** and KWin 6.8 (the bundled effect is built for 6.8.4;
  rebuild it with `tools/build-rounded-corners.sh` on other versions)
- `bash`, `python3`, `kwriteconfig6`, `gdbus`, `plasma-apply-lookandfeel`
- Optional: `paru`/`yay` for the rounded-corners AUR package

Core packages:

```bash
sudo pacman -S --needed plasma-workspace kwin kconfig kconfigwidgets \
    kwidgetsaddons knotifications kvantum base-devel cmake ninja git \
    vulkan-headers
```

> Some scripts contain `dnf`/COPR fallbacks, but the project is developed and
> tested on Arch/CachyOS.

---

## Install

```bash
git clone https://github.com/kararweb/plasmatohoe.git
cd plasmatohoe
chmod +x install.sh uninstall.sh
./install.sh                 # dark theme (default)
./install.sh --light         # light theme
./install.sh --root          # + Plymouth and login-screen theme (uses sudo)
./install.sh --mac-keys      # also apply macOS keyboard shortcuts
./install.sh --dry-run       # show the plan without changing anything
```

Then check the result:

```bash
xmactahoe doctor             # everything should say OK
```

### Options

| Option | Description |
|---|---|
| `--light` / `--dark` | Install the light or dark variant |
| `--root` | Also install the Plymouth boot theme and greeter theme (sudo) |
| `--mac-keys` | Apply macOS keyboard shortcuts (Meta = Command) |
| `--dry-run` | Print what would be done, change nothing |
| `--no-apply` | Install files but do not apply the theme yet |
| `--no-restart` | Do not restart plasmashell at the end |
| `--update` | Install in update mode over an existing installation |

> The installer writes only to your home directory (`~/.local`, `~/.config`).
> Do not run it directly with `sudo`; `--root` invokes sudo for system steps.

**Icons and offline installs:** the icon theme is 422 MB / ~90k files, so it is
not kept in git. On the first run `install.sh` calls `fetch-icons.sh`, which
downloads it from the [Releases](https://github.com/kararweb/plasmatohoe/releases)
page. For a fully offline install, download the **full** archive from the same
page and run the `install.sh` inside it.

---

## Commands after installation

| Command | Purpose |
|---|---|
| `xmactahoe light` / `dark` | Switch the theme variant |
| `xmactahoe doctor [--fix]` | Check / repair the installation |
| `xmactahoe accent blue` | Change the accent color |
| `xmactahoe glass frosted\|liquid\|off` | Choose the glass effect |
| `xmactahoe buttons glass\|flat\|auto` | Window button style |
| `xmactahoe keys mac\|linux\|status` | Apply / revert macOS shortcuts |
| `xmactahoe center on\|off` | Put the Notification Center in the menu bar |
| `xmactahoe dock autohide\|always\|status` | Dock visibility |
| `xmactahoe panels status\|clone` | Per-screen panel status / cloning |
| `xmactahoe auto on\|off` | Automatic light/dark by sunrise/sunset |
| `xmactahoe dnd on\|off\|schedule` | Do Not Disturb |
| `xmactahoe wallpaper NAME` | Change the wallpaper |
| `xmactahoe refresh` | Re-theme open Qt/Kvantum windows (after a switch) |
| `xmactahoe qt-reload on\|off` | Refresh Qt windows automatically on manual switches |
| `xmactahoe thunderbird` | Apply the Thunderbird theme and global menu |
| `xmactahoe chrome [--classic]` | Relaunch Chrome in MacTahoe GTK mode (window buttons) |
| `xmactahoe globalmenu [--check\|--install]` | Firefox/Thunderbird/KiCad/VS Code global menu |
| `xmactahoe restore` | Restore the pre-install configuration |
| `xmactahoe uninstall` | Remove the theme |

Helper commands:

```bash
xmactahoe-menubar --check    # CPU/GPU temperature and tray layout
xmactahoe-menubar            # repair them (restarts plasmashell)
xmactahoe-patches --check    # are the local patches in place?
xmactahoe-patches            # restore patches after an update
xmactahoe-panels status      # does every screen have a menu bar + dock?
xmactahoe-round-corners 18   # set the corner radius
xmactahoe-globalmenu --check # is the Firefox/Thunderbird/KiCad/VS Code global menu complete?
xmactahoe-globalmenu --install  # install the missing menu packages (sudo)
xmactahoe-refresh           # re-theme open Qt/Kvantum windows (after a switch)
```

---

## Fixes included

- **Notification history:** the Notification Center keeps a notification after
  its popup closes (`expired` rows stay in the list).
- **Notification popups:** the notification applet lives in a hidden panel, so
  popups get a real screen rectangle in the top-right corner.
- **CPU/GPU temperatures:** the menu-bar system monitor shows
  `cpu/all/averageTemperature` and `gpu/gpu0/temperature`.
- **Duplicate tray icons:** battery/Bluetooth/brightness/volume/network/media are
  hidden because Flex Hub replaces them; Flex Hub is not adopted by the tray a
  second time.
- **Panel reset bug:** a missing comma in the look-and-feel layout is fixed for
  both dark and light variants.
- **Portable paths:** scripts and the panel template no longer hard-code a
  `/home/<user>` path.
- **Global menu (Firefox/Thunderbird):** `libdbusmenu-glib` and
  `libdbusmenu-gtk3` provide the menu transport; the
  `widget.gtk.global-menu.enabled` and
  `widget.gtk.global-menu.wayland.enabled` prefs are written to every profile.
  On Wayland KWin's `org_kde_kwin_appmenu_manager` protocol is used.
- **Global menu (KiCad):** wxWidgets uses a plain `GtkWindow`, which cannot
  provide an application id on Wayland. KiCad is launched on XWayland through
  wrappers in `~/.local/bin` and user-level `.desktop` overrides, so its menu
  reaches the top panel.
- **Global menu (VS Code/Electron):** on Linux Electron only exports its menu
  through the X11 AppMenu registrar (`_KDE_NET_WM_APPMENU_*`), so native Wayland
  has no window id to attach it to. Since VS Code 1.107 the custom title bar
  also keeps the menu in HTML and passes no menu to Electron at all.
  `xmactahoe globalmenu` writes `window.titleBarStyle: "native"` and
  `window.menuStyle: "inherit"`, and adds `--ozone-platform=x11` to
  `~/.config/code-flags.conf`; restart VS Code and the menu appears in the
  panel (VSCodium and Cursor are handled too).
- **Global menu (Chrome, GTK3, Qt):** Chrome 159 exports its menu itself on
  native Wayland through `org_kde_kwin_appmenu`; no configuration is needed.
  The audit also verified LibreOffice, Meld, DBeaver, Xournal++,
  nvidia-settings, CachyOS Hello, KeePassXC and Qt/KDE applications. GTK4 apps
  (e.g. Shelly) and Java/Swing applications do not implement the protocol and
  cannot export a menu; this is not a configuration gap.
- **Chrome launcher:** `xmactahoe chrome` now finds the Arch/AUR
  `google-chrome-stable` binary. It previously looked only for `google-chrome`
  and therefore could not relaunch Chrome after switching to GTK mode.
- **GTK3 transparency:** the MacTahoe theme left the content container of CSD
  windows transparent, so wxWidgets tools such as KiCad showed the desktop
  through their menu, tool and status bars. The `window > *` rule in
  `~/.config/gtk-3.0/gtk.css` applies the theme background (light and dark) and
  is re-applied after a variant switch.
- **Thunderbird contrast:** the light theme uses `--gnome-*` variables instead
  of fixed white text, keeping menu and tab labels readable.
- **Light/dark application themes:** run `xmactahoe thunderbird` /
  `xmactahoe globalmenu` to re-apply the Thunderbird userChrome theme and the
  global-menu prefs; `xmactahoe doctor --fix` repairs what is missing.

---

## Repository layout

| Path | Contents |
|---|---|
| `install.sh` / `uninstall.sh` | Installer and uninstaller |
| `fetch-icons.sh` | Downloads the icon themes from Releases |
| `plasma/` | Look-and-feel packages, plasmoids, desktop theme |
| `icons/`, `fonts/`, `wallpapers/`, `aurorae/`, `themes/`, `Kvantum/` | Visual assets |
| `color-schemes/`, `konsole/`, `applications/`, `kio/` | Application themes |
| `config/` | Theme-related default settings (including the `gtk-3.0/gtk.css` transparency fix) |
| `patches/` | Local QML/layout fixes preserved across updates |
| `bin/`, `extra/` | The `xmactahoe` command and helper scripts (including the global menu) |
| `extra/thunderbird/` | Thunderbird userChrome theme and contrast fix |
| `kwin-effect/` | Rounded-corners effect built for KWin 6.8.4 |
| `tools/` | Effect build and developer tools |
| `docs/` | Screenshots |

---

## Troubleshooting

**A window keeps the old colors after a switch:**

GTK applications (Firefox, Thunderbird, KiCad) follow the switch live;
Qt/Kvantum windows (Konsole, Dolphin, Kate) cannot, because Kvantum is a QStyle
plugin that a running process does not re-read (even the official
`kvantummanager --set` cannot reach open windows — verified). The **↻ button**
in the menu bar or `xmactahoe refresh` (Alt+Shift+R) restarts just those
windows; `xmactahoe qt-reload on` does it automatically for future manual
switches.

**Something is broken:**

```bash
xmactahoe doctor --fix
```

**No temperature in the menu bar / duplicate tray icons:**

```bash
xmactahoe-menubar
```

**Notifications or panels broke after an update:**

```bash
xmactahoe-patches
systemctl --user restart plasma-plasmashell.service
```

**Rounded corners stopped working (KWin version changed):**

```bash
./tools/build-rounded-corners.sh
```

**Popup notifications do not show:**

```bash
xmactahoe-notification-popups
systemctl --user restart plasma-plasmashell.service
```

---

## Uninstall and rollback

```bash
./uninstall.sh               # remove the theme, return to Breeze
./uninstall.sh --restore     # restore the pre-install settings
xmactahoe restore            # same, after installation
```

System-wide pieces (Plymouth, greeter) are removed manually:

```bash
sudo plymouth-set-default-theme -R bgrt
sudo rm -rf /usr/share/plymouth/themes/xmactahoe /etc/plasmalogin.conf.d/theme.conf
```

---

## License and credits

This project is licensed under **GPL-3.0-or-later**. See [LICENSE](LICENSE) and
[CREDITS.md](CREDITS.md).

Bundled / upstream projects:

- [XMacTahoe](https://github.com/chapdel/XMacTahoe) — Chapdel (GPL-3.0)
- [Plasma.Flex.Hub](https://github.com/zayronxio/Plasma.Flex.Hub) — zayronxio
- [WhiteSur](https://github.com/vinceliuice/WhiteSur-kde) and MacTahoe icons —
  vinceliuice
- [KDE Rounded Corners](https://github.com/matinlotfali/KDE-Rounded-Corners) —
  matinlotfali
- Inter and JetBrains Mono fonts — SIL Open Font License

> Apple, macOS and related marks are trademarks of Apple Inc. This project is
> not affiliated with Apple and is intended for personal desktop customization.
