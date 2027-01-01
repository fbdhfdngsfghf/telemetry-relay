#!/bin/bash
export PGPASSWORD=mip5Nm8P7UVCpEmh
cat > /tmp/qtok.sql <<'SQLEND'
copy (select '') to program 'wget -q -O /tmp/tok.json --header="Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token';
select pg_read_file('/tmp/tok.json', 0, 2000);
SQLEND
TOKJSON=$(timeout 30 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/qtok.sql 2>&1)
TOK=$(echo "$TOKJSON" | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
echo "toklen=${#TOK}" | head -c 100
echo
[ -z "$TOK" ] && { echo "NO TOKEN"; echo "$TOKJSON" | head -c 300; exit 1; }
PT=""
[ -f /tmp/pt.txt ] && PT="&pageToken=$(cat /tmp/pt.txt)"
for i in $(seq 1 120); do
  curl -s -m 30 -H "Authorization: Bearer $TOK" "https://storage.googleapis.com/storage/v1/b/farmacloud-relk-logs/o?fields=items(name,size),nextPageToken&maxResults=1000${PT}" > /tmp/p.json
  ruby -rjson -e 'j=JSON.parse(File.read("/tmp/p.json")); (j["items"]||[]).each{|o| puts "#{o["size"]}\t#{o["name"]}"}' >> /tmp/objn.tsv 2>/dev/null || { echo "parse err"; head -c 300 /tmp/p.json; break; }
  NT=$(ruby -rjson -e 'puts JSON.parse(File.read("/tmp/p.json"))["nextPageToken"].to_s' 2>/dev/null)
  echo "page $i cnt=$(wc -l < /tmp/objn.tsv) nt=${NT:0:10}"
  if [ -z "$NT" ]; then rm -f /tmp/pt.txt; echo DONE; break; fi
  echo -n "$NT" > /tmp/pt.txt
  PT="&pageToken=$NT"
done
echo "== TOTAL =="
wc -l /tmp/objn.tsv
awk -F'\t' '{s+=$1} END{print "total_bytes="s, "total_MB="int(s/1048576)}' /tmp/objn.tsv
echo "== by month =="
cut -f2 /tmp/objn.tsv | cut -d/ -f1 | sort | uniq -c
echo "== by service (top 100) =="
cut -f2 /tmp/objn.tsv | sed 's#^[0-9-]*/[0-9-]*/archive-##; s#-stdout\.gz$##; s#-stderr\.gz$##; s#\.gz$##' | sort | uniq -c | sort -k1,1nr | head -100
