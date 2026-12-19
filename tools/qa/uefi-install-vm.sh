#!/bin/sh
# BravOS QA - UEFI + Secure Boot machine with an empty 16 GB disk and the ISO as CD (usage: uefi-install-vm.sh [iso])
# Run from anywhere; uses the repository's build/ folder. Kernel and initrd for the live
# machine are extracted from the ISO into build/qa-kernel/ the first time.
set -e
REPO=$(cd "$(dirname "$0")/../.." && pwd)
cd "$REPO/build"
ISO=${1:-$REPO/build/bravos.iso}
[ -f disk-uefi.qcow2 ] || qemu-img create -f qcow2 disk-uefi.qcow2 16G
[ -f vars.fd ] || cp /usr/share/OVMF/OVMF_VARS_4M.ms.fd vars.fd
exec qemu-system-x86_64 -machine q35,smm=on -global driver=cfi.pflash01,property=secure,value=on -m 3584 -smp 2 -drive if=pflash,format=raw,unit=0,file=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd,readonly=on -drive if=pflash,format=raw,unit=1,file=vars.fd -vga none -device virtio-vga,xres=1280,yres=800 -drive file=disk-uefi.qcow2,if=none,id=hd -device virtio-blk-pci,drive=hd,bootindex=2 -drive file=$ISO,media=cdrom,readonly=on,if=none,id=cd -device ide-cd,drive=cd,bootindex=1 -usb -device usb-tablet -monitor unix:/tmp/qmon.sock,server,nowait -qmp unix:/tmp/qmp.sock,server,nowait -serial unix:/tmp/ser.sock,server,nowait -display none -nic user,model=virtio-net-pci
