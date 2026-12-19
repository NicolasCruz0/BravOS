---
name: bravos-security
description: Keep BravOS secure and light - firewall, privileges (polkit, pkexec, sudo), signing keys for downloads, updates, factory reset, services, autostarts, package and firmware slimming. Use before every release and whenever a package, service, download or privileged action is added.
---

# BravOS security and lightness (former security and updates agent)

## Security checklist

- `ufw` enabled, deny incoming. Listening sockets in a live session must be localhost only
  (`ss -tulpn`): CUPS on 127.0.0.1, nothing else.
- Not installed: openssh-server, avahi-daemon, cups-browsed, apport/whoopsie.
- Privileges: root scripts live in `/usr/local/sbin`, are started only with `pkexec`
  (administrator password) and never read files from a user's home. Passwordless sudo only
  exists in the live session (casper). polkit rules: only `50-bravos-timezone.rules`
  (local, active, administrator).
- Downloads: HTTPS only (`--proto '=https' --tlsv1.2`), apt repositories with `signed-by`,
  and the key's fingerprint checked before it is trusted.
- User files read by session scripts are validated (theme name `[a-z0-9-]`, colour hex).
- `sysctl` hardening in `/etc/sysctl.d/60-bravos.conf`; AppArmor stays enabled.
- Updates: unattended-upgrades (security, updates, Brave); Ubuntu Pro ads and timers off.
- Run `shellcheck -S warning` on every script.

## Lightness budget

- Session processes after login (measure with `ps -eo rss,comm --sort=-rss`): no file indexer
  (Tracker masked), no Store service, no printer applet at login.
- Services: no OpenVPN server unit, no NetworkManager-wait-online, no motd-news, no Ubuntu
  Pro timers; CUPS starts on demand (socket).
- `dpkg` excludes in `/etc/dpkg/dpkg.cfg.d/bravos-slim` (applied to updates too): docs (but
  not `copyright`), man and translations outside the six languages, unused icon themes,
  data-centre and ARM firmware.
- Compare ISO size and RAM after login with the previous release in the results.

## Factory reset

`bravos-reset` -> `bravos-reset-request` (root) marks the request; the initramfs script
`30bravos_reset` wipes the persistence (`upper`, `work`) on the next boot.
