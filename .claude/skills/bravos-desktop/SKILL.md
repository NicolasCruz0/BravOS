---
name: bravos-desktop
description: Change the BravOS desktop - labwc (windows, shortcuts), Waybar (bar modules), fuzzel menus (Settings), notifications, lock screen, desktop widgets and calendar. Use for anything the user sees on the desktop that is not a theme colour.
---

# BravOS desktop (former desktop/UX agent)

## Where things are

- Session start: `overlay/etc/skel/.config/labwc/autostart` -> `bravos-session-init`, which
  renders the templates in `overlay/usr/share/bravos/templates/` with `envsubst`
  (only exported variables are replaced: `export` every new one).
- Menus: `bravos-settings` and its submenus (`bravos-*`), built with `fuzzel --dmenu`.
  Texts: `T_*` in `overlay/usr/local/lib/bravos/i18n.sh`, six languages.
- Widgets and calendar: `bravos-widgets` (Python GTK 3 + gtk-layer-shell). Only one calendar
  on screen: the bar's calendar sends SIGUSR1/SIGUSR2 to the desktop widgets to hide/show them.
- Capture: `bravos-screenshot` (grim + slurp, copies with wl-copy) and `bravos-record`
  (wf-recorder; webcam = mpv window with app-id `bravos-webcam`, placed by the window rule in
  `rc.xml`; sound via `@DEFAULT_MONITOR@` or the default microphone). The red dot in the bar
  is `bravos-rec-status`.
- Lock: `bravos-lock` (swaylock) with the picture from `bravos-lock-image`.

## Versions in Ubuntu 24.04 and their limits

- **labwc 0.7.1** has no `onRelease`: never bind a lone modifier (`Super_L`), it blocks every
  Super + key shortcut. Apps menu = Super+A and Alt+F1. No magnifier: zoom = output scale
  (`bravos-zoom`). No virtual outputs. Reload with `kill -HUP $(pgrep -x labwc)`.
- **Waybar 0.9.24**: custom modules ignore `tooltip-format`; give the tooltip as the second
  line of `exec` output. The `image` module exists; the clock calendar is a tooltip only.
- **fuzzel**: menus are reliable by keyboard; a helper that counts lines must pass the
  items on to fuzzel (`printf ... | fuzzel`), not consume stdin.
- GTK 4/libadwaita apps get dark mode only through the portal:
  `overlay/usr/share/xdg-desktop-portal/labwc-portals.conf` must keep `default=gtk`.

## Check

Valid JSON after rendering, no `${` left in generated files, then QEMU screenshots
(`bravos-qa`) in a dark and a light theme, with Larger text on.

## AI assistant (RF-56)

`bravos-assistant` is a Skydive-style helper: Claude computer use (`computer_toolset_20260801`,
tool_use blocks carry `toolset_name: "computer"`, results echo it). Super+Space opens the
prompt bar and Super+Escape stops the agent. Input goes through `wlrctl` (virtual pointer,
relative moves: go to the corner first) and `wtype` (virtual keyboard). Screenshots are
taken with `grim` and sent at no more than 1280 px wide, with the overlays hidden.

Keep these guarantees when you change it:
- the frame and the Stop pill stay visible while the agent acts;
- `ask_user` runs before any sensitive action, and No is the default answer;
- SHOW mode blocks every acting action;
- the agent stops after 60 actions;
- the key stays in a 600 file and is never logged.

Test it with `--replay tools/qa/assistant-*.json`, which needs no key or network.
Antigravity CLI (`agy`) is offered only as an optional terminal agent from
Settings › Assistant.
