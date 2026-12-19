#!/bin/sh
# BravOS QA - the same UEFI machine booting only the installed disk
# Run from anywhere; uses the repository's build/ folder. Kernel and initrd for the live
# machine are extracted from the ISO into build/qa-kernel/ the first time.
set -e
REPO=$(cd "$(dirname "$0")/../.." && pwd)
cd "$REPO/build"
exec qemu-system-x86_64 -machine q35,smm=on -global driver=cfi.pflash01,property=secure,value=on -m 3584 -smp 2 -drive if=pflash,format=raw,unit=0,file=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd,readonly=on -drive if=pflash,format=raw,unit=1,file=vars.fd -vga none -device virtio-vga,xres=1280,yres=800 -drive file=disk-uefi.qcow2,if=none,id=hd -device virtio-blk-pci,drive=hd,bootindex=2 -usb -device usb-tablet -monitor unix:/tmp/qmon.sock,server,nowait -qmp unix:/tmp/qmp.sock,server,nowait -serial unix:/tmp/ser.sock,server,nowait -display none -nic user,model=virtio-net-pci
