#!/bin/bash
TOK=$(curl -s -m 8 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
echo "== accountsbackend-nginx full matching lines =="
curl -s -m 120 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/download/storage/v1/b/farmacloud-relk-logs/o/2027-01%2F2027-01-01%2Farchive-prod-accountsbackend-nginx-stdout.gz?alt=media" | gzip -dc > /tmp/lg1.txt 2>/dev/null
ls -la /tmp/lg1.txt
grep -a -i -E 'cpay|credencial' /tmp/lg1.txt | head -25
echo "== accountsbackend-php grep =="
curl -s -m 120 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/download/storage/v1/b/farmacloud-relk-logs/o/2027-01%2F2027-01-01%2Farchive-prod-accountsbackend-php-stdout.gz?alt=media" | gzip -dc > /tmp/lg2.txt 2>/dev/null
ls -la /tmp/lg2.txt
echo -n "matches: "; grep -a -i -c -E 'cpay|credencial' /tmp/lg2.txt
grep -a -i -E 'cpay|credencial' /tmp/lg2.txt | head -20
echo "== sample log format =="
head -3 /tmp/lg2.txt
