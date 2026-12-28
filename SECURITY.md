# Security policy

## Reporting a vulnerability

Please **do not open a public issue** for security problems. Use GitHub's private
reporting instead: **Security → Report a vulnerability** in this repository.
You will get an answer within 7 days. Please include the BravOS version (or commit), what
you did, what happened and, if possible, how to reproduce it.

## Supported versions

Only the latest release and the `main` branch receive security fixes.

## What BravOS does to stay secure

- Built from Ubuntu 24.04 LTS with every security update applied at build time;
  unattended-upgrades keeps installed systems patched.
- Firewall on (no incoming connections), no network services listening, AppArmor enabled,
  kernel and network hardening in `overlay/etc/sysctl.d/60-bravos.conf`.
- Administrator actions go through `pkexec` and ask for the password; no root script reads
  files from a user's home folder.
- Third-party repositories (Brave, Waydroid) are added only over HTTPS, with `signed-by`
  keys whose fingerprints can be pinned in `overlay/etc/bravos/trusted-keys`.
- Optional full-disk encryption (LUKS) in the installer; Secure Boot through Ubuntu's signed
  shim and GRUB.

## Verifying a release

Each release publishes `SHA256SUMS` for the ISO. Check it before writing the USB:

```sh
sha256sum -c SHA256SUMS
```

## Maintainer

BravOS is developed and maintained by **Nicolas Cruz** ([LinkedIn](https://www.linkedin.com/in/nicolas-cruz00)).
