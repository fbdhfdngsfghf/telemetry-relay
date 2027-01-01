echo "== ports on 10.17.0.13 =="
for p in 22 80 443 2019 27017 9001 8080 8000 5432 6379 9200 3000 5000 8001 8081 8088 8443 9090 8082 7001; do (timeout 2 bash -c "echo > /dev/tcp/10.17.0.13/$p" 2>/dev/null && echo -n "open:$p ") ; done; echo
echo "== viewer chunk =="
cat /tmp/av.js | head -c 3000
echo; echo "== grep v1 endpoints in main =="
grep -o -E '"v1/[A-Za-z0-9/_{}.?=&:-]{1,70}"' /tmp/main.js | sort | uniq -c | sort -rn | head -80
echo "== grep signup tokens =="
grep -o -E '[A-Za-z0-9_/.:-]{0,40}(signup|SIGNUP|sign-up)[A-Za-z0-9_/.:-]{0,40}' /tmp/main.js | sort -u | head -40
