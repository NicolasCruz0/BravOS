---
name: bravos-build
description: Build the BravOS root filesystem and ISO, change the package list, and configure the Calamares installer (partitions, encryption, GRUB, post-install). Use for build.sh, packages.list, casper, GRUB menus and anything about installing BravOS to disk.
---

# BravOS build (former base system architect)

## Build

```sh
WORK=$PWD/build OUT=$PWD/build/bravos.iso setsid nohup ./build.sh > build/build.log 2>&1 < /dev/null &
```
About 9 minutes when `build/rootfs` exists (it is reused; packages are only added).
`build.sh`: debootstrap noble -> apt install `packages.list` with `--no-install-recommends`
-> copy `overlay/` -> services -> slimming (`bravos-security`) -> initramfs -> squashfs
-> GRUB (BIOS + signed shim/GRUB for UEFI Secure Boot) -> hybrid ISO with xorriso.

## Packages

- One package per line in `packages.list`, grouped by comment. Ask for each new one: is it
  needed on every machine? What does it pull in (`apt-cache depends --recurse`)?
- Use `linux-image-generic`, not `linux-generic` (that one adds ~110 MB of headers).

## Live USB

casper with `persistent`: casper creates the `writable` partition on first boot. The ISO
must be built the Ubuntu way (`-partition_offset 16`, appended EFI partition) or
persistence fails with "Device or resource busy".

## Installer (Calamares 3.3) - lessons learned

- `grubcfg` only writes its `defaults` when `/etc/default/grub` does not exist; on Ubuntu
  it always exists. Put GRUB settings in `/etc/default/grub.d/bravos.cfg` from
  `bravos-postinstall` (theme, `gfxterm`).
- Encryption needs `cryptsetup` + `cryptsetup-initramfs` in the image, `luksbootkeyfile`
  before `initramfscfg` in `settings.conf`, `luksGeneration: luks1` (GRUB 2.12 cannot open
  LUKS2/argon2), and in the target `KEYFILE_PATTERN="/crypto_keyfile.bin"`, `UMASK=0077`
  and the `initramfs` option on the root line of `/etc/crypttab`. Without them the
  installed system stops at the initramfs shell.
- `bravos-postinstall` runs inside the target before the bootloader; it removes casper
  and Calamares.
- Test both firmware types: BIOS, and UEFI with Secure Boot and encryption (`bravos-qa`).
