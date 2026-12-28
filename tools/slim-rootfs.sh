#!/bin/sh
# BravOS - remove from an existing root filesystem the files that
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
# etc/dpkg/dpkg.cfg.d/bravos-slim excludes (dpkg only applies it to new installs).
# Usage: tools/slim-rootfs.sh <rootfs>
set -e
R=${1:?rootfs}
before=$(du -sxm "$R" | cut -f1)
find "$R/usr/share/doc" -mindepth 1 \( -type f -o -type l \) ! -name copyright -delete
find "$R/usr/share/doc" -mindepth 1 -type d -empty -delete
for d in "$R"/usr/share/man/*; do case ${d##*/} in man*) ;; *) rm -rf "$d" ;; esac; done
for d in "$R"/usr/share/locale/* "$R"/usr/share/help/*; do
  case ${d##*/} in locale.alias|C|en*|es*|fr*|de*|pt*|it*) ;; *) rm -rf "$d" ;; esac
done
rm -rf "$R"/usr/share/icons/ePapirus* "$R"/usr/share/icons/Humanity*
for f in mellanox mrvl/prestera qcom qed netronome dpaa2 cxgb4 bnx2x liquidio; do
  rm -rf "$R/usr/lib/firmware/$f"
done
# package lists (~220 MB) are downloaded again on the first boot with Internet
find "$R/var/lib/apt/lists" -maxdepth 1 -type f ! -name lock -delete
echo "slim-rootfs: $before MB -> $(du -sxm "$R" | cut -f1) MB"
