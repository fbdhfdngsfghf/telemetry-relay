#!/bin/bash
echo "== all services count/size =="
awk -F'\t' '{n=$2; sub(/^[0-9-]+\/[0-9-]+\/archive-/,"",n); sub(/-stdout\.gz$|-stderr\.gz$|\.gz$/,"",n); cnt[n]++; sz[n]+=$1} END{for(k in cnt) printf "%s\t%d\t%.1fMB\tavg=%.1fMB\n", k, cnt[k], sz[k]/1048576, sz[k]/1048576/cnt[k]}' /tmp/objn.tsv | sort -t$'\t' -k3,3nr | head -60
echo "== keyword services =="
awk -F'\t' '{print $2}' /tmp/objn.tsv | grep -i -E 'pay|caja|pos|checkout|merchant|webhook|cobr|credit|debit|tarjeta' | sed 's#^[0-9-]*/[0-9-]*/##' | sort -u | head -20
echo "== sample prod-other 2027-01-01 =="
grep '2027-01/2027-01-01/archive-prod-other' /tmp/objn.tsv | head -5
echo "== newest 30 objects (2027-01) =="
grep '^.*\t2027-01/' /tmp/objn.tsv | head -80 | cut -f2 | sed 's#2027-01/2027-01-01/##'
