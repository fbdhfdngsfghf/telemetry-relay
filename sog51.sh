#!/bin/bash
echo "done_total=$(wc -l < /tmp/grep_done.lst)"
awk -F'\t' 'NR==FNR{d[$0]=1; next} ($2 in d){n++; s+=$1; bydate[substr($2,1,10)]+=1; bydateb[substr($2,1,10)]+=$1; svc[substr($2,index($2,"archive-")+8)]++} END{for(k in bydate) printf "%s %d objs %.0fMB\n", k, bydate[k], bydateb[k]/1048576; printf "TOTAL objs=%d bytes=%.0fMB\n", n, s/1048576}' /tmp/grep_done.lst /tmp/objn.tsv | sort
echo "== total distinct services in bucket =="
awk -F'\t' '{n=$2; sub(/^[0-9-]+\/[0-9-]+\/archive-/,"",n); print n}' /tmp/objn.tsv | sort -u | wc -l
echo "== distinct dates sampled =="
cut -c1-10 /tmp/grep_done.lst | sort -u | wc -l
