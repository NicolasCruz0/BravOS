#!/bin/bash
# BravOS - construye la ISO en vivo desde cero.
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
# Uso (como root, en Ubuntu 24.04):  sudo ./build.sh
# Requiere: debootstrap squashfs-tools xorriso grub-pc-bin grub-common mtools
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$HERE/build}"
ROOT="$WORK/rootfs"
ISO_DIR="$WORK/iso"
OUT="${OUT:-$HERE/bravos-$(date +%Y%m%d).iso}"
MIRROR="${MIRROR:-http://archive.ubuntu.com/ubuntu}"
SUITE=noble

mkdir -p "$WORK"

# 1. Sistema base
if [ ! -x "$ROOT/bin/bash" ]; then
  debootstrap --variant=minbase --include=systemd-sysv,dbus,locales "$SUITE" "$ROOT" "$MIRROR"
fi

cat > "$ROOT/etc/apt/sources.list" <<EOF
deb $MIRROR $SUITE main restricted universe multiverse
deb $MIRROR $SUITE-updates main restricted universe multiverse
deb $MIRROR $SUITE-security main restricted universe multiverse
EOF

# 2. Montajes para trabajar dentro del sistema
mounts() {
  mount --bind /dev "$ROOT/dev"; mount --bind /dev/pts "$ROOT/dev/pts"
  mount -t proc proc "$ROOT/proc"; mount -t sysfs sys "$ROOT/sys"
  mount -t tmpfs tmpfs "$ROOT/run"
}
umounts() { for m in run sys proc dev/pts dev; do umount -lf "$ROOT/$m" 2>/dev/null || true; done; }
trap umounts EXIT
mounts
cp /etc/resolv.conf "$ROOT/etc/resolv.conf" 2>/dev/null || true

# Evita que los servicios arranquen dentro del chroot
printf '#!/bin/sh\nexit 101\n' > "$ROOT/usr/sbin/policy-rc.d"; chmod +x "$ROOT/usr/sbin/policy-rc.d"

# 3. Paquetes
# Files never installed (docs, other languages, unused icons and firmware), also on updates
install -D -m 644 "$HERE/overlay/etc/dpkg/dpkg.cfg.d/bravos-slim" "$ROOT/etc/dpkg/dpkg.cfg.d/bravos-slim"
PKGS=$(grep -v '^\s*#' "$HERE/packages.list" | grep -v '^\s*$' | tr '\n' ' ')
chroot "$ROOT" /bin/bash -c "
  set -e
  export DEBIAN_FRONTEND=noninteractive
  printf '%s UTF-8\n' en_US.UTF-8 en_GB.UTF-8 es_ES.UTF-8 fr_FR.UTF-8 de_DE.UTF-8 pt_BR.UTF-8 pt_PT.UTF-8 it_IT.UTF-8 > /etc/locale.gen
  locale-gen
  echo 'LANG=en_US.UTF-8' > /etc/default/locale
  ln -sf /usr/share/zoneinfo/Etc/UTC /etc/localtime; echo Etc/UTC > /etc/timezone
  apt-get update
  # Every package at its latest security and bug-fix version (noble-updates, noble-security)
  apt-get -y dist-upgrade
  apt-get install -y --no-install-recommends $PKGS
  apt-get install -y linux-firmware
  # Removed from the list (the root filesystem is reused between builds)
  apt-get purge -y linux-generic linux-headers-generic 'linux-headers-*' lxpolkit 2>/dev/null || true
  apt-get autoremove --purge -y
"

# 4. Archivos propios del sistema
cp -a "$HERE/overlay/." "$ROOT/"
chmod 755 "$ROOT"/usr/local/bin/bravos-* "$ROOT"/usr/local/sbin/bravos-*

chroot "$ROOT" /bin/bash -c "
  set -e
  echo bravos > /etc/hostname
  # US keyboard by default (changed in Settings > Keyboard layout)
  sed -i 's/^XKBLAYOUT=.*/XKBLAYOUT=\"us\"/' /etc/default/keyboard || echo 'XKBLAYOUT=\"us\"' > /etc/default/keyboard
  # Servicios
  systemctl enable NetworkManager bluetooth cups.socket systemd-timesyncd bravos-firstboot.service bravos-flatpak-update.timer unattended-upgrades
  systemctl set-default multi-user.target
  # Light and private: no OpenVPN server unit, no waiting for the network at boot, printing
  # starts on demand, no Ubuntu Pro timers or news/ads fetched from the Internet
  systemctl disable openvpn.service NetworkManager-wait-online.service cups.service \
    motd-news.timer ua-timer.timer ubuntu-advantage.service ua-reboot-cmds.service 2>/dev/null || true
  # (disabling cups.service also disables its socket and path units: turn those back on)
  systemctl enable cups.socket cups.path
  pro config set apt_news=false >/dev/null 2>&1 || true
  # NetworkManager gestiona todas las interfaces
  printf '[keyfile]\nunmanaged-devices=none\n' > /etc/NetworkManager/conf.d/10-bravos.conf
  # Cortafuegos activo, sin puertos abiertos (RNF-06)
  sed -i 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
  # Grupos para el usuario en vivo
  echo 'ADDUSER_GROUPS=\"audio video netdev bluetooth plugdev lpadmin\"' >> /etc/casper.conf
  # Catálogo de apps de Ubuntu para la tienda (necesita appstream ya instalado)
  apt-get update
  appstreamcli refresh-cache --force || true
  # Terminal extras for every user (neofetch on open, aliases)
  grep -q bravos/bashrc.sh /etc/skel/.bashrc || echo '[ -f /usr/local/lib/bravos/bashrc.sh ] && . /usr/local/lib/bravos/bashrc.sh' >> /etc/skel/.bashrc
  # BravOS owl: icon cache and boot splash (Plymouth)
  gtk-update-icon-cache -f /usr/share/icons/hicolor || true
  update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth /usr/share/plymouth/themes/bravos/bravos.plymouth 200
  update-alternatives --set default.plymouth /usr/share/plymouth/themes/bravos/bravos.plymouth
  update-initramfs -u -k all
  apt-get clean
"
rm -f "$ROOT/usr/sbin/policy-rc.d"
umounts; trap - EXIT
# Remove files the slim rules exclude that were installed before the rules existed
sh "$HERE/tools/slim-rootfs.sh" "$ROOT"

# 5. Imagen en vivo
rm -rf "$ISO_DIR"; mkdir -p "$ISO_DIR/casper" "$ISO_DIR/boot/grub"
cp "$ROOT"/boot/vmlinuz-* "$ISO_DIR/casper/vmlinuz"
cp "$ROOT"/boot/initrd.img-* "$ISO_DIR/casper/initrd"
mksquashfs "$ROOT" "$ISO_DIR/casper/filesystem.squashfs" -comp zstd -noappend -e boot/initrd.img-* -wildcards
du -sx --block-size=1 "$ROOT" | cut -f1 > "$ISO_DIR/casper/filesystem.size"
mkdir -p "$ISO_DIR/.disk"; echo "BravOS $(date +%Y%m%d)" > "$ISO_DIR/.disk/info"

# Boot menu with the BravOS owl (GRUB theme in grub-theme/)
mkdir -p "$ISO_DIR/boot/grub/fonts" "$ISO_DIR/boot/grub/themes/bravos"
cp "$ROOT/usr/share/grub/unicode.pf2" "$ISO_DIR/boot/grub/fonts/"
cp "$ROOT"/usr/share/grub/themes/bravos/* "$ISO_DIR/boot/grub/themes/bravos/"

cat > "$ISO_DIR/boot/grub/grub.cfg" <<'GRUBEOF'
set timeout=5
set default=0
if loadfont /boot/grub/fonts/unicode.pf2; then
  set gfxmode=auto
  insmod all_video
  insmod gfxterm
  insmod png
  terminal_output gfxterm
  set theme=/boot/grub/themes/bravos/theme.txt
fi
# Con "persistent", la primera vez que arranca desde un USB grabado con la ISO,
# casper crea en el espacio libre del USB una particion "writable" y guarda ahi
# todos los cambios (apps, Wi-Fi, archivos, Android). En DVD o VM no la usa.
menuentry "BravOS (save changes to the USB drive)" {
  linux /casper/vmlinuz boot=casper persistent quiet splash locale=en_US.UTF-8 keyboard-configuration/layoutcode=us ---
  initrd /casper/initrd
}
menuentry "BravOS (try without saving anything)" {
  linux /casper/vmlinuz boot=casper nopersistent quiet splash locale=en_US.UTF-8 keyboard-configuration/layoutcode=us ---
  initrd /casper/initrd
}
menuentry "BravOS (safe graphics mode)" {
  linux /casper/vmlinuz boot=casper persistent nomodeset locale=en_US.UTF-8 ---
  initrd /casper/initrd
}
GRUBEOF

# Imagen híbrida (USB/DVD, BIOS y UEFI con Secure Boot), con el mismo esquema que las
# ISO oficiales de Ubuntu: el sistema de archivos va en la partición 1, para que casper
# pueda crear y montar la partición de persistencia "writable" en el mismo USB.
# BIOS: GRUB de i386-pc. UEFI: shim + GRUB firmados por Ubuntu (Secure Boot).
mkdir -p "$ISO_DIR/boot/grub/i386-pc" "$ISO_DIR/EFI/boot"
cp /usr/lib/grub/i386-pc/*.mod /usr/lib/grub/i386-pc/*.lst "$ISO_DIR/boot/grub/i386-pc/"
grub-mkimage -O i386-pc-eltorito -p /boot/grub -o "$ISO_DIR/boot/grub/i386-pc/eltorito.img" \
  biosdisk iso9660 part_msdos part_gpt normal linux search configfile echo
cp "$ROOT/usr/lib/shim/shimx64.efi.signed.latest" "$ISO_DIR/EFI/boot/bootx64.efi"
cp "$ROOT/usr/lib/shim/mmx64.efi" "$ISO_DIR/EFI/boot/mmx64.efi"
cp "$ROOT/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed" "$ISO_DIR/EFI/boot/grubx64.efi"

EFI_IMG="$WORK/efi.img"
rm -f "$EFI_IMG"; truncate -s 10M "$EFI_IMG"
mformat -i "$EFI_IMG" ::
mmd -i "$EFI_IMG" ::/EFI ::/EFI/boot
mcopy -i "$EFI_IMG" "$ISO_DIR"/EFI/boot/*.efi ::/EFI/boot/

rm -f "$OUT"
xorriso -as mkisofs -r -V BRAVOS -o "$OUT" -J -joliet-long -l \
  --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
  -partition_offset 16 --mbr-force-bootable \
  -append_partition 2 0xef "$EFI_IMG" -appended_part_as_gpt \
  -iso_mbr_part_type a2a0d0ebe5b9334487c068b6b72699c7 \
  -c /boot.catalog \
  -b /boot/grub/i386-pc/eltorito.img -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
  -eltorito-alt-boot -e --interval:appended_partition_2:all:: -no-emul-boot \
  "$ISO_DIR"
echo "ISO lista: $OUT"
