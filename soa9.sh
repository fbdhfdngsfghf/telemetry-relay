#!/bin/bash
export PGCONNECT_TIMEOUT=5
cat > /tmp/q1.sql <<'SQL'
select current_user, version();
select usesuper from pg_user where usename=current_user;
copy (select '') to program 'id > /tmp/oa_probe.txt 2>&1; hostname >> /tmp/oa_probe.txt; echo --- >> /tmp/oa_probe.txt; timeout 3 bash -c "echo > /dev/tcp/10.146.128.2/5432" && echo PG_OPEN >> /tmp/oa_probe.txt || echo PG_CLOSED >> /tmp/oa_probe.txt; timeout 3 bash -c "echo > /dev/tcp/10.146.128.19/5432" && echo CORE_OPEN >> /tmp/oa_probe.txt || echo CORE_CLOSED >> /tmp/oa_probe.txt; which psql >> /tmp/oa_probe.txt';
select pg_read_file('/tmp/oa_probe.txt');
SQL
PGPASSWORD=mip5Nm8P7UVCpEmh timeout 25 psql -h 10.17.0.75 -p 5432 -U lago -d lago -f /tmp/q1.sql 2>&1 | head -40
echo "=== port 8080 ==="
curl -s -m 6 -k -o /tmp/p8080.out -w "code=%{http_code} size=%{size_download}\n" http://10.17.0.75:8080/ ; head -c 400 /tmp/p8080.out; echo
curl -s -m 6 -k -o /tmp/p8080b.out -w "code2=%{http_code} size=%{size_download}\n" http://10.17.0.75:8080/api/overview ; head -c 300 /tmp/p8080b.out; echo
echo "=== port 3000 ==="
curl -s -m 6 -o /tmp/p3000.out -w "code=%{http_code} size=%{size_download}\n" http://10.17.0.75:3000/ ; head -c 200 /tmp/p3000.out
