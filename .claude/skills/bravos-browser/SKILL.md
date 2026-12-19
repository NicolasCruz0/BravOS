---
name: bravos-browser
description: Install and update Brave on BravOS, set its policies, keep the Brave session running and handle web apps installed from Brave. Use for anything about Brave in BravOS.
---

# BravOS browser (former browser agent)

- Install: `bravos-firstboot` adds Brave's apt repository with `signed-by` and installs
  `brave-browser` as soon as there is Internet. Before a release, compare the key's
  fingerprint with the one Brave publishes and pin it in the script (`bravos-security`).
- Session: `bravos-browser --session` starts Brave at login and starts it again if it closes;
  `bravos-browser` alone opens a window.
- Policies: `overlay/etc/brave/policies/managed/bravos.json` (metrics reporting off, no
  background mode, no promotional tabs, restore the last session, no default-browser
  prompt). Add a policy only with a one-line reason in the project doc.
- Web apps: installed from Brave's menu, they appear as `.desktop` files in
  `~/.local/share/applications` and show in the apps menu (fuzzel) without changes.
- Updates come from the same apt repository (unattended-upgrades allows its origin).
- Not testable in the build sandbox (Brave's servers are blocked): test on a machine with
  Internet and say so in the results.
