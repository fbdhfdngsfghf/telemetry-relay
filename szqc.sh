export PGPASSWORD='mip5Nm8P7UVCpEmh'
psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -120
CREATE TEMP TABLE tz(x text);
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 60 psql -h 10.146.128.19 -U postgres -d core -Atc "select u.id,u.email,u.password,u.role_id,u.organization_admin,u.status_id from users u where organization_id=2266 order by u.id"';
SELECT 'FL|'||x FROM tz;
TRUNCATE tz;
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 60 psql -h 10.146.128.19 -U postgres -d core -Atc "select organization_type_id, count(*), min(organization_username) from organizations group by 1 order by 2 desc limit 15"';
SELECT 'OT|'||x FROM tz;
SQL
echo done_zqc
