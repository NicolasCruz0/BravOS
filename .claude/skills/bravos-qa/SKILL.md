---
name: bravos-qa
description: Test a BravOS ISO in QEMU - live session with serial console, UEFI with Secure Boot, disk install with encryption - and record each requirement's status. Use after every change and before every release, in a run separate from the one that made the change.
---

# BravOS QA (former QA agent)

You test; you never change system files in the same run. Results go to `bravos-planning`.

## Machines (scripts in `tools/qa/`)

- `live-vm.sh [iso]`: live session, kernel booted directly with `console=ttyS0`, 3584 MB
  (6 GB gets the host killed), sound card. It extracts the kernel and initrd from the ISO
  into `build/qa-kernel/` (delete that folder after rebuilding the ISO).
- `uefi-install-vm.sh`: q35 + OVMF Secure Boot (`OVMF_CODE_4M.secboot.fd`, fresh copy of
  `OVMF_VARS_4M.ms.fd`), empty 16 GB disk, ISO as CD.
- `uefi-disk-vm.sh`: same machine booting the installed disk only.

## Helpers

`shot.py "screendump /tmp/x.ppm" "sendkey ret"` (QEMU monitor), `ser.py WAIT "cmd"`
(serial console, user `bravos`, no password), `qclick.py X Y` (absolute click on a
1280x800 screen), `qtype.py "text"` (types with US key codes), `hover.py` (moves the pointer),
`qdrag.py X0 Y0 X1 Y1` (drags, for area selection).

## Known traps

- Commands from the serial console are an inactive session: polkit refuses them. Test
  anything that asks for permission from the graphical session (terminal Ctrl+Alt+T).
- The screen locks after a few idle minutes: send small mouse moves during long waits.
- `qtype.py` assumes a US layout; an installed system with another layout mistypes symbols.
- GTK 4 buttons need a second click after the pointer arrives; two quick clicks are not a
  double click (use Enter on the selection).
- Everything is 10-50x slower than real hardware (TCG): boot time is not measurable.
- Internet: Ubuntu's archive works through the host proxy (HTTPS only); Brave, Flathub and
  Waydroid are blocked in the sandbox.

## Report

For each requirement: status, one-line note, screenshot. Say plainly what was not tested
and why. Put the screenshots on one sheet (`pruebas-bravos-*.png`).
