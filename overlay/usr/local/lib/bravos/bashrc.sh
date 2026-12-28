# BravOS - added to every terminal (sourced from ~/.bashrc)
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
# System info with the BravOS logo when a terminal opens (Settings > Appearance)
if [ -f "$HOME/.config/bravos/fetch-on-terminal" ] && [ -n "$PS1" ] && [ -z "$BRAVOS_FETCHED" ] \
   && command -v neofetch >/dev/null; then
  export BRAVOS_FETCHED=1
  neofetch
fi
alias monitor='btop'
