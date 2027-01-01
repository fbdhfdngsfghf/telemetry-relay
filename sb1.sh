B=http://10.17.0.13
echo "== signup POST /api/v1/users =="
J='{"name":"artex op","email":"roomydrepeatebeac7@icloud.com","password":"Artex#Signup2027!x","source":"FORM"}'
curl -s -m 12 -D /tmp/h1 -o /tmp/b1 -w "code=%{http_code}\n" -X POST -H "Content-Type: application/json" -d "$J" $B/api/v1/users
head -20 /tmp/h1; head -c 1200 /tmp/b1; echo
echo "== login POST /api/v1/login =="
curl -s -m 12 -D /tmp/h2 -o /tmp/b2 -w "code=%{http_code}\n" -X POST -H "Content-Type: application/x-www-form-urlencoded" -d "username=roomydrepeatebeac7@icloud.com&password=Artex%23Signup2027%21x" $B/api/v1/login
head -20 /tmp/h2; head -c 500 /tmp/b2; echo
