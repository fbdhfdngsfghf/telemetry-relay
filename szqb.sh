export PGPASSWORD='mip5Nm8P7UVCpEmh'
psql -h 10.17.0.75 -U lago -d lago -At <<'SQL' 2>&1 | head -60
CREATE TEMP TABLE tz(x text);
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 60 psql -h 10.146.128.19 -U postgres -d core -Atc "select id,organization_username,organization_type_id from organizations where organization_username ilike ''%farmacloud%'' or organization_username ilike ''%cpay%'' or organization_username ilike ''%cred%'' or organization_username ilike ''%xrob%'' limit 20"';
SELECT 'ORG|'||x FROM tz;
COPY tz FROM PROGRAM 'PGPASSWORD=qSRhEWLc53zh timeout 60 psql -h 10.146.128.19 -U postgres -d core -Atc "select o.organization_username, count(*) from users u join organizations o on o.id=u.organization_id group by 1 order by 2 desc limit 15"';
SELECT 'TOP|'||x FROM tz;
SQL
echo done_zqb
