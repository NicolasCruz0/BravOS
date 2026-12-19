---
name: bravos-docs
description: Write BravOS documentation - README, the project doc (Claude Doc "BravOS"), test results, translations of system texts and licence notices. Use whenever a change is finished or a release is prepared.
---

# BravOS documentation (former documentation agent)

- Language: documentation in Spanish (the product owner's language), short sentences,
  no jargon without a one-line explanation. The system itself is in English.
- `README.md`: how to build, use from USB, install, the Settings table, shortcuts,
  appearance, and one "Pruebas" section per test round (what works, bugs fixed with cause,
  what was not tested and why).
- Project doc "BravOS": architecture, composition, comparison, requirements (tab
  "Requisitos" with statuses), the agent and its skills, results per round.
- System texts: every `T_*` in `overlay/usr/local/lib/bravos/i18n.sh` exists in the six
  languages (en, es, fr, de, pt_BR, it); keep menu items short enough for Larger text.
- Licences: palettes adapted from Catppuccin, Nord, Gruvbox, Dracula, Tokyo Night (MIT);
  owl logo and wallpapers are original (`tools/owl.svg`, `tools/make_wallpapers.py`);
  Brave, Ubuntu and Android are trademarks of their owners - never use their logos.
