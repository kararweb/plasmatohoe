# Changelog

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
