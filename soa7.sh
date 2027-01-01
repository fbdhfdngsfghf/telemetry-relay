#!/bin/bash
for n in 10.17.0.35 10.17.0.4 10.17.0.97 10.17.0.98 10.17.0.99 10.17.0.100 10.17.0.102 10.17.0.113 10.17.0.115 10.17.0.119; do
  c1=$(curl -sk -m 4 -o /tmp/k.out -w "%{http_code}" "https://$n:10250/healthz" 2>/dev/null)
  c2=$(curl -sk -m 4 -o /tmp/k2.out -w "%{http_code}" "https://$n:10250/pods" 2>/dev/null)
  c3=$(curl -sk -m 4 -o /tmp/k3.out -w "%{http_code}" "https://$n:6443/version" 2>/dev/null)
  echo "$n k10250_healthz=$c1 k10250_pods=$c2 api6443=$c3"
  if [ "$c2" = "200" ]; then head -c 200 /tmp/k2.out; echo; fi
done
echo "--- try exec endpoint anonymous ---"
curl -sk -m 5 -o /tmp/ke.out -w "exec=%{http_code}\n" "https://10.17.0.35:10250/run/prod/gateway-5bd99d844-5ds6d/gateway-php?cmd=id" ; head -c 300 /tmp/ke.out; echo
echo "--- 10255 pods on one node ---"
curl -s -m 5 -o /tmp/p.json -w "10255=%{http_code}\n" http://10.17.0.35:10255/pods; wc -c /tmp/p.json
