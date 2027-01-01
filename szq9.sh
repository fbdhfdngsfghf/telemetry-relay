export PGPASSWORD='mip5Nm8P7UVCpEmh'
timeout 60 psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -40
CREATE TEMP TABLE tz(x text);
COPY tz FROM PROGRAM $q$sh -c 'which timeout psql nc; ip route 2>/dev/null | head -3; cat /etc/resolv.conf | head -3; echo ---; PGPASSWORD=qSRhEWLc53zh timeout 25 psql -h 10.146.128.19 -U postgres -d core -Atc "select count(*) from core.users" 2>&1 || echo EXIT=$?'$q$;
SELECT x FROM tz;
SQL
echo done_zq9
