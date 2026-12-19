# BravOS - on login on the first console, start the desktop
# Language chosen in Settings > Language (English by default)
[ -f "$HOME/.config/bravos/locale" ] && . "$HOME/.config/bravos/locale"
export LANG="${LANG:-en_US.UTF-8}" LANGUAGE="${LANGUAGE:-en_US:en}"
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  # En máquinas virtuales sin GPU, renderizado por software
  systemd-detect-virt -q && export WLR_RENDERER=pixman
  mkdir -p "$HOME/.cache"
  exec labwc > "$HOME/.cache/labwc.log" 2>&1
fi
[ -f ~/.bashrc ] && . ~/.bashrc
