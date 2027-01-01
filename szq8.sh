echo "=== pg probe 10.17.0.75:5432 ==="
export PGPASSWORD='mip5Nm8P7UVCpEmh'
timeout 15 psql -h 10.17.0.75 -U lago -d lago -Atc "select current_user, version();" 2>&1 | head -5
timeout 15 psql -h 10.17.0.75 -U lago -d lago -Atc "select rolname, rolsuper, rolcreaterole from pg_roles where rolname=current_user;" 2>&1 | head -5
timeout 15 psql -h 10.17.0.75 -U lago -d lago -Atc "select count(*) from information_schema.tables where table_schema='public';" 2>&1 | head -3
echo "=== test COPY FROM PROGRAM basic ==="
timeout 20 psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -20
CREATE TEMP TABLE tzq(x text);
COPY tzq FROM PROGRAM 'id; hostname; which psql';
SELECT x FROM tzq;
SQL
echo "=== test reach Cloud SQL core from pg container ==="
timeout 40 psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -20
CREATE TEMP TABLE tzq2(x text);
COPY tzq2 FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 20 psql -h 10.146.128.19 -U postgres -d core -At -c "select count(*) from core.users" 2>&1';
SELECT x FROM tzq2;
SQL
echo done_zq8
