---
name: bravos-planning
description: Turn a BravOS request into numbered requirements, a task list and release notes, and keep the requirement statuses current. Use at the start of any BravOS change and when preparing a release for approval.
---

# BravOS planning (former orchestrator)

## From request to requirements

1. Read the "Requisitos" tab of the project doc (link in `README.md`) and find the
   requirement the request touches. If none fits, add `RF-xx` (next free number) or `RNF-xx`.
2. Write each requirement as one testable sentence in Spanish, with a phase (1, 2 or 3).
3. Split the work into tasks that each end in a file change and a check, for example
   "add module to `waybar-config.jsonc` - check: JSON valid, module visible in QEMU".

## Statuses

Only four values, set only after a QA run (`bravos-qa`):
- **Funciona** - tested end to end and correct.
- **Parcial** - part works, or real hardware is missing; the note says which part.
- **Sin probar** - implemented but could not be tested here; the note says why.
- **Pendiente** - planned for a later phase.
Update the summary line (counts) whenever a status changes.

## Release notes (for the user's approval)

One short section in the project doc and in `README.md`, in Spanish:
what is new, bugs found and fixed (cause in one line each), what is still untested and why.
Never publish an ISO or call a release final without the user's explicit "yes".
