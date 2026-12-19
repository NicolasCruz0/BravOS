---
name: bravos-hardware
description: Wi-Fi, Ethernet, VPN, Bluetooth, sound and microphone, screens and scaling, brightness, battery, power modes and firmware on BravOS. Use when a device does not work or a hardware setting is added.
---

# BravOS hardware (former hardware agent)

| Area | Tools | BravOS pieces |
|---|---|---|
| Network, VPN | NetworkManager, nm-applet, nmcli | `bravos-wifi`, Advanced network (nm-connection-editor); WireGuard is built in |
| Bluetooth | BlueZ, blueman | `bravos-bluetooth-toggle`, bar module |
| Sound | PipeWire, WirePlumber (`wpctl`), pavucontrol | bar module, media keys in `rc.xml` |
| Screens | wlr-randr, wdisplays | `bravos-displays` saves the layout on close and restores it at login; `bravos-zoom` |
| Power | power-profiles-daemon, swayidle, UPower | `bravos-powermode`, `bravos-power` |
| Firmware | fwupd, gnome-firmware | Settings > System > Firmware |

## Rules

- Firmware files: keep everything an amd64 laptop or desktop can use; data-centre and ARM
  firmware is excluded in `bravos-security`. If a device lacks firmware, check
  `dmesg | grep -i firmware` before adding anything back.
- A setting that changes hardware must survive a reboot (test it twice in QEMU).
- Not testable in QEMU: battery, brightness, a second physical screen, temperature sensors,
  pairing a real Bluetooth device. Mark them "Sin probar" with that reason.
