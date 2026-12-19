#!/bin/sh
# BravOS QA - live session with serial console (usage: live-vm.sh [iso])
# Run from anywhere; uses the repository's build/ folder. Kernel and initrd for the live
# machine are extracted from the ISO into build/qa-kernel/ the first time.
set -e
REPO=$(cd "$(dirname "$0")/../.." && pwd)
cd "$REPO/build"
ISO=${1:-$REPO/build/bravos.iso}
K=$REPO/build/qa-kernel; mkdir -p "$K"
[ -f "$K/vmlinuz" ] || xorriso -osirrox on -indev "$ISO" -extract /casper/vmlinuz "$K/vmlinuz" -extract /casper/initrd "$K/initrd" 2>/dev/null
exec qemu-system-x86_64 -m 3584 -smp 2 -vga none -device virtio-vga,xres=1280,yres=800 -drive file="$ISO",media=cdrom,readonly=on -kernel "$K/vmlinuz" -initrd "$K/initrd" -append "boot=casper console=tty1 console=ttyS0,115200 locale=en_US.UTF-8 ---" -audiodev none,id=snd -device intel-hda -device hda-duplex,audiodev=snd -usb -device usb-tablet -monitor unix:/tmp/qmon.sock,server,nowait -qmp unix:/tmp/qmp.sock,server,nowait -serial unix:/tmp/ser.sock,server,nowait -display none -nic user,model=virtio-net-pci
