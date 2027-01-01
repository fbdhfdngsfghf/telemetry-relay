#!/bin/bash
echo "=== host ==="
id; hostname; hostname -I 2>/dev/null; cat /proc/1/cgroup | head -3
echo "=== resolv ==="
head -5 /etc/resolv.conf
echo "=== tools ==="
for t in psql curl python3 ruby nc; do printf '%s=' $t; command -v $t || echo NO; done
echo "=== net check to Cloud SQL ==="
for t in 10.146.128.2:5432 10.146.128.19:5432 10.146.128.6:5432 10.146.128.1:5432; do h=${t%:*}; p=${t#*:}; timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null && echo "$t OPEN" || echo "$t closed"; done
echo "=== try auth oauth ==="
export PGCONNECT_TIMEOUT=4
PGPASSWORD=4jtEZ1LtH2rs timeout 12 psql -h 10.146.128.2 -U postgres -d oauth -Atc "select current_user,version();" 2>&1 | head -3
echo "=== env hint ==="
env | grep -iE "lago|database|postgres|redis" | head -10
echo "=== route ==="
ip route 2>/dev/null | head -5
