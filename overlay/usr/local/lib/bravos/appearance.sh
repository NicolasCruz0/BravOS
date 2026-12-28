# BravOS - read ~/.config/bravos/appearance safely (sourced by session scripts).
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
# The file is never run: only KEY=value lines for known keys, and only known values.
bravos_read_appearance() {
  CFG="$HOME/.config/bravos"
  [ -f "$CFG/appearance" ] || { mkdir -p "$CFG"; cp /etc/skel/.config/bravos/appearance "$CFG/appearance"; }
  # Read the settings as plain values (never run the file): KEY=value lines only
  for k in THEME WALLPAPER ACCENT BAR_POS BAR_STYLE BAR_TRANSPARENT ICONS WIDGETS; do
    eval "$k=\$(sed -n 's/^$k=//p' \"\$CFG/appearance\" | tail -n 1)"
  done
  # Only known values: a broken or edited file falls back to the defaults
  case "$THEME" in *[!a-z0-9-]*|'') THEME=bravos-dark ;; esac
  case "$ACCENT" in [0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]) ;; *) ACCENT= ;; esac
  [ "$BAR_POS" = top ] || BAR_POS=bottom
  [ "$BAR_STYLE" = floating ] || BAR_STYLE=docked
  [ "$BAR_TRANSPARENT" = yes ] || BAR_TRANSPARENT=no
  [ "$ICONS" = adwaita ] || ICONS=papirus

}
bravos_read_appearance
