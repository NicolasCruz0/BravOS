#!/bin/sh
# BravOS - checks that run on every push and pull request (and locally: tools/ci/check.sh).
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
set -e
cd "$(dirname "$0")/../.."
fail=0

echo "== shellcheck"
scripts=$(grep -rlE '^#!/bin/(ba)?sh' overlay/usr/local tools build.sh overlay/etc/initramfs-tools 2>/dev/null)
# shellcheck disable=SC2086
shellcheck -S warning -x $scripts || fail=1
shellcheck -S warning -s sh overlay/usr/local/lib/bravos/*.sh || fail=1

echo "== python"
for f in $(grep -rlE '^#!/usr/bin/(env )?python3' overlay/usr/local tools); do
  python3 -B -c "import sys,ast; ast.parse(open(sys.argv[1]).read(), sys.argv[1])" "$f" || fail=1
done

echo "== XML (labwc, menus)"
xmllint --noout overlay/etc/skel/.config/labwc/rc.xml || fail=1

echo "== JSON (bar template, Brave policies)"
python3 - <<'PY' || fail=1
import json, re, sys
t = open('overlay/usr/share/bravos/templates/waybar-config.jsonc').read()
t = re.sub(r'^\s*//.*$', '', t, flags=re.M)
t = re.sub(r'\$\{[A-Z_0-9]+\}', '1', t)          # template variables
json.loads(t)
for p in ['overlay/etc/brave/policies/managed/bravos.json']:
    json.load(open(p))
print('ok')
PY

echo "== translations: every T_* text in the six languages"
python3 - <<'PY' || fail=1
import re
blocks = re.split(r'\n\s*(?:\S+\))\s*\n', open('overlay/usr/local/lib/bravos/i18n.sh').read())
sets = [set(re.findall(r'^\s*(T_[A-Z0-9_]+)=', b, re.M)) for b in blocks]
sets = [s for s in sets if len(s) > 20]
allk = set().union(*sets)
missing = [sorted(allk - s) for s in sets if allk - s]
if len(sets) != 6 or missing:
    raise SystemExit('languages found: %d, missing keys: %s' % (len(sets), missing[:3]))
print('ok: 6 languages, %d texts each' % len(allk))
PY

echo "== nothing private in the repository"
if git grep -nIE 'BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY|PrivateKey *=|ghp_[A-Za-z0-9]{20}|AKIA[0-9A-Z]{16}' -- . ':!tools/ci/check.sh'; then
  echo "possible secret found"; fail=1
fi

exit $fail
