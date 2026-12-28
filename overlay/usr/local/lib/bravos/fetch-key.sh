# BravOS - download an apt repository signing key safely (sourced by root scripts).
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
# bravos_fetch_key NAME URL DEST
#  - HTTPS only, TLS 1.2 or newer, time limit;
#  - the file must be an OpenPGP key;
#  - if /etc/bravos/trusted-keys has NAME=<fingerprint>[,<fingerprint>...], every key in
#    the file must be one of them, otherwise it is refused. Without a pinned value the fingerprint is
#    written to the journal (tag bravos-keys) so it can be checked and pinned.
bravos_fetch_key() {
  name=$1 url=$2 dest=$3
  tmp=$(mktemp -d) || return 1
  if ! curl -fsSL --proto '=https' --tlsv1.2 --max-time 60 -o "$tmp/key" "$url"; then
    rm -rf "$tmp"; echo "bravos-keys: cannot download $name key" >&2; return 1
  fi
  if head -c 40 "$tmp/key" | grep -q 'BEGIN PGP'; then
    gpg --batch --dearmor -o "$tmp/key.gpg" "$tmp/key" || { rm -rf "$tmp"; return 1; }
  else
    mv "$tmp/key" "$tmp/key.gpg"
  fi
  fprs=$(gpg --batch --show-keys --with-colons "$tmp/key.gpg" 2>/dev/null | awk -F: '/^fpr:/{print $10}')
  if [ -z "$fprs" ]; then
    rm -rf "$tmp"; echo "bravos-keys: $name key is not an OpenPGP key" >&2; return 1
  fi
  want=$(sed -n "s/^$name=//p" /etc/bravos/trusted-keys 2>/dev/null | tr -d ' ' | tr a-f A-F | tr ',' '\n')
  if [ -n "$want" ]; then
    for f in $fprs; do                       # every key in the file must be a pinned one
      if ! printf '%s\n' "$want" | grep -qx "$f"; then
        logger -t bravos-keys "REFUSED $name key: fingerprint $f is not pinned"
        rm -rf "$tmp"; echo "bravos-keys: $name key fingerprint does not match" >&2; return 1
      fi
    done
  else
    logger -t bravos-keys "$name key not pinned; fingerprint(s): $(echo $fprs)"
  fi
  install -m 644 "$tmp/key.gpg" "$dest"
  rm -rf "$tmp"
}
