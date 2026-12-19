---
name: bravos-product-design
description: Add or change a BravOS theme, wallpaper or bar style, or review the look of a new BravOS image. Use when the task is about colours, themes, wallpapers, the bar, menus, icons or fonts of BravOS.
---

# BravOS product design

## Add a theme

1. Copy `overlay/usr/share/bravos/themes/bravos-dark.theme` to `<id>.theme` and set
   `THEME_NAME`, `THEME_MODE` (dark or light) and the 12 colours (hex, no `#`).
2. Add the wallpaper colours for `<id>` to `THEMES` in `tools/make_wallpapers.py` and run
   `python3 tools/make_wallpapers.py overlay/usr/share/backgrounds/bravos`.
3. Check contrast: `C_FG` on `C_BG` and `C_FG` on `C_SURFACE` must be at least 4.5:1;
   `C_ACCENT` on `C_BG` at least 3:1.
4. Render it without building the image (from the project folder):
   ```sh
   T=$(mktemp -d); mkdir -p $T/.config/bravos
   sed "s/^THEME=.*/THEME=<id>/" overlay/etc/skel/.config/bravos/appearance > $T/.config/bravos/appearance
   # point the script at the overlay paths, then:
   HOME=$T sh <patched bravos-session-init>
   ```
   Every generated file in `$T/.config` must contain no `${`.
5. Build, boot in QEMU, apply the theme from Settings > Appearance and take screenshots
   of: desktop, Settings menu, Files, terminal with neofetch, a notification.

## Change the bar

Edit `overlay/usr/share/bravos/templates/waybar-config.jsonc` (modules) and
`waybar-style.css` (look). Variables: `${BAR_POS}`, `${BAR_RADIUS}`, `${CHIP_BG}`,
`${C_*}`, `${FS_BAR}`; texts come from `T_*` in `overlay/usr/local/lib/bravos/i18n.sh`
(add every new text in the six languages).

## Review a release

Go through the checklist below for each theme, with
Larger text on and off, in English and Spanish, and report each problem with its
screenshot and the file to change.

## Review checklist

- Contrast: body text at least 4.5:1 on its background in every theme (light ones too).
- Consistency: bar, menus, terminal, notifications, window borders, GTK 3 and GTK 4 apps
  and the widgets use the same palette.
- Text fits: no truncated menu items with Larger text on, in the six languages.
- One accent: only the primary action uses the accent colour.
- Defaults first: a new user gets a good-looking system without opening Appearance.
- Nothing requires the terminal.

## Research

Keep `docs/design/trends.md` current (what people love and dislike about Linux
customization) and turn findings into RF-xx requirements with `bravos-planning`.
Prefer one preset that applies everywhere over a new knob. Never ship third-party artwork
without a licence that allows it.
