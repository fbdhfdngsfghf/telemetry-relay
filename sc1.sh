echo "=== prod reachability from dev ==="
for t in 10.17.0.75:443 10.17.0.75:3000 10.17.0.75:80 10.17.0.10:3306 10.17.0.10:6379 10.17.0.13:80 10.64.6.7:80 10.17.0.35:10255 10.146.128.19:5432 10.146.128.6:5432; do h=${t%:*}; p=${t#*:}; timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null && echo "$t OPEN" || echo "$t closed"; done
echo "=== probe 10.17.0.75:443 ==="
curl -sk -m 8 -D /tmp/h75 -o /tmp/p75.out https://10.17.0.75/ 2>&1; head -12 /tmp/h75; head -c 300 /tmp/p75.out; echo
echo "=== probe 10.17.0.75:3000 ==="
curl -s -m 6 -D /tmp/h75b -o /tmp/p75b.out http://10.17.0.75:3000/ 2>&1; head -8 /tmp/h75b; head -c 200 /tmp/p75b.out; echo
echo "=== probe 10.64.6.7:80 ==="
curl -s -m 6 -D /tmp/h67 -o /tmp/p67.out http://10.64.6.7/ 2>&1; head -8 /tmp/h67; head -c 300 /tmp/p67.out; echo
echo "=== probe 10.17.0.13:80 ==="
curl -s -m 6 -D /tmp/h13 -o /tmp/p13.out http://10.17.0.13/ 2>&1; head -8 /tmp/h13; head -c 200 /tmp/p13.out; echo
