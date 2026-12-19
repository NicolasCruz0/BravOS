---
name: bravos-apps
description: App Store (GNOME Software with Ubuntu and Flathub), .deb files, default apps, the terminal and neofetch, and Android apps with Waydroid on BravOS. Use when adding, removing or opening applications.
---

# BravOS apps (former applications agent)

- Store: gnome-software + PackageKit (Ubuntu) + Flatpak plugin (Flathub). It is not
  autostarted (it uses ~150 MB); it starts when opened. Flatpak updates: `bravos-flatpak-update.timer`.
- `.deb`: `/etc/xdg/mimeapps.list` sends `application/vnd.debian.binary-package` to
  `gnome-software-local-file-packagekit.desktop`, so a double click in Files installs it.
- Default apps: `overlay/etc/xdg/mimeapps.list`. Hidden launchers go in
  `overlay/usr/local/share/applications` with `NoDisplay=true`.
- Terminal: foot; neofetch with the owl runs once per terminal tree
  (`overlay/usr/local/lib/bravos/bashrc.sh`, flag `BRAVOS_FETCHED`).
- Android: Settings > Enable Android apps -> `bravos-android-install` (root, via pkexec) adds
  the Waydroid repository and checks the binder module; `bravos-android` starts the
  session, multi-window mode and F-Droid.
- When testing installs in QEMU, start the Store from the graphical session (a terminal in
  the session or Files), never from the serial console: polkit refuses inactive sessions.
