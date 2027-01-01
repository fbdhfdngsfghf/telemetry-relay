echo "=== fresh bills pods from kubelet 10255 ==="
for n in 10.17.0.35 10.17.0.97 10.17.0.98 10.17.0.99 10.17.0.100 10.17.0.102 10.17.0.113 10.17.0.115 10.17.0.119; do
  curl -s -m 5 "http://$n:10255/pods" -o /tmp/p_$n.json
  echo -n "$n: "; grep -o '"name":"billingapi-[^"]*"' /tmp/p_$n.json | head -3 | tr '\n' ' '; echo
done
echo "=== billingapi pod IPs ==="
cat /tmp/p_*.json 2>/dev/null | tr '{' '\n' | grep -o '"name":"billingapi[^}]*' | grep -o '"podIP":"[0-9.]*"' | sort -u | head
echo "=== all prod pod IPs matching billing ==="
python3 - 2>/dev/null || true
for ip in 10.64.13.24 10.64.6.49; do
  echo "-- $ip:3000 --"
  curl -s -m 6 -o /tmp/h_$ip -w "code=%{http_code} t=%{time_total}\n" "http://$ip:3000/"
  head -c 200 /tmp/h_$ip; echo
  curl -s -m 6 -o /tmp/h2_$ip -w "health code=%{http_code} t=%{time_total}\n" "http://$ip:3000/health"
  head -c 200 /tmp/h2_$ip; echo
done
echo "=== try graphql probe to pod ==="
curl -s -m 8 -X POST -H 'Content-Type: application/json' -d '{"query":"{ __typename }"}' -w "\ncode=%{http_code}\n" http://10.64.13.24:3000/graphql | head -c 400
