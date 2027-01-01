export PGPASSWORD='mip5Nm8P7UVCpEmh'
psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -30
CREATE TEMP TABLE tz(x text);
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 60 psql -h 10.146.128.19 -U postgres -d core -Atc "select count(*) from users where password is not null"';
SELECT 'CNT='||x FROM tz;
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 60 psql -h 10.146.128.19 -U postgres -d core -Atc "select id,email,password from users where password is not null order by id limit 5"';
SELECT 'ROW='||x FROM tz;
SQL
echo done_zqa
