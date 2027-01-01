#!/bin/bash
echo "== provider impl =="
grep -rn "ClientResourceProvider" /tmp/ab/web/src /tmp/ab/web/config | head -20
echo "== provider file =="
for f in $(grep -rl "class .*ClientResourceProvider\|implements ClientResourceProvider" /tmp/ab/web/src 2>/dev/null); do echo "--- $f"; cat "$f"; done | head -150
echo "== grep resource sql =="
grep -rn -i "resource" /tmp/ab/web/src/Api/Infrastructure --include=*.php | head -30
