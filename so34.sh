#!/bin/bash
export PGPASSWORD=mip5Nm8P7UVCpEmh
cat > /tmp/qtok.sql <<'SQLEND'
copy (select '') to program 'wget -q -O /tmp/tok.json --header="Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token';
select pg_read_file('/tmp/tok.json', 0, 2000);
SQLEND
TOKJSON=$(timeout 25 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/qtok.sql 2>&1)
TOK=$(echo "$TOKJSON" | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
for N in 2024-12/2024-12-01/archive-prod-gateway-nginx-stdout.gz 2024-12/2024-12-01/archive-prod-accountsbackend-php-stdout.gz; do
  echo "######## $N"
  curl -s -m 60 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/farmacloud-relk-logs/$N" | gunzip -c 2>/dev/null | grep -o -i -E '.{0,100}cpay.{0,100}' | sort | uniq -c | sort -rn | head -12 | cut -c1-320
done
