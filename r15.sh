#!/bin/bash
echo "=== BASIC ==="
id; hostname; uname -r
ip -4 addr 2>/dev/null | grep -w inet | head -4
echo --tools--
for t in psql curl python3 python mysql redis-cli nc dig getent mongosh mongo; do printf '%s=' $t; command -v $t || echo NO; done
echo --resolv--
head -5 /etc/resolv.conf

echo "=== DNS ==="
for h in redis.prod postgres coreback-postgres postgres.prod mariadb-yourls novu-mongo-prod novu-redis-prod meilisearch yourls redis; do printf '%s => ' $h; getent hosts $h | head -2 | tr '\n' ' '; echo; done

echo "=== TCP 10.146.128.x ==="
for t in 10.146.128.19:5432 10.146.128.2:5432 10.146.128.6:5432; do h=${t%:*}; p=${t#*:}; if timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null; then echo "$t OPEN"; else echo "$t closed"; fi; done

echo "=== PG coreback 10.146.128.19 ==="
export PGCONNECT_TIMEOUT=4
PGPASSWORD=qSRhEWLc53zh timeout 10 psql -h 10.146.128.19 -U postgres -d postgres -Atc "select version();" 2>&1 | head -2
PGPASSWORD=qSRhEWLc53zh timeout 10 psql -h 10.146.128.19 -U postgres -d postgres -Atc "select datname,pg_size_pretty(pg_database_size(datname)) from pg_database order by 2 desc;" 2>&1 | head -20

echo "=== PG farmapremium 10.146.128.2 ==="
PGPASSWORD=4jtEZ1LtH2rs timeout 10 psql -h 10.146.128.2 -U postgres -d postgres -Atc "select datname,pg_size_pretty(pg_database_size(datname)) from pg_database order by 2 desc;" 2>&1 | head -20

echo "=== PG farmaoffice 10.146.128.6 ==="
PGPASSWORD=107Zqoo9lyVK timeout 10 psql -h 10.146.128.6 -U postgres -d postgres -Atc "select datname,pg_size_pretty(pg_database_size(datname)) from pg_database order by 2 desc;" 2>&1 | head -20

echo "=== kubelet 10255 extra endpoints (10.17.0.35) ==="
for p in logs/ runningpods stats/summary metrics configz version spec healthz; do printf '%-16s => ' "$p"; code=$(curl -s -m 4 -o /tmp/kx.out -w '%{http_code} %{size_download}' "http://10.17.0.35:10255/$p"); echo "$code"; head -c 200 /tmp/kx.out | tr '\n' ' '; echo; done

echo "=== GCP metadata ==="
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/service-accounts/default/email; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/service-accounts/default/scopes | head -c 400; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/project/project-id; echo
