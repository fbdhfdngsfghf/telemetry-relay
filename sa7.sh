B=http://10.17.0.13
Z=000000000000000000000000
p(){ echo "--- $1"; shift; curl -s -m 12 -w "\n[%{http_code}]\n" "$@" | head -c 700; echo; }
p "cv with ids" "$B/api/v1/consolidated-api/view?applicationId=$Z&pageId=$Z"
p "cv pageId only" "$B/api/v1/consolidated-api/view?pageId=$Z"
p "pages/public/0" "$B/api/v1/pages/public/$Z"
p "pages/public/abc" "$B/api/v1/pages/public/abc"
p "applications/public/0" "$B/api/v1/applications/public/$Z"
p "applications/view/0" "$B/api/v1/applications/view/$Z"
p "execute GET" "$B/api/v1/actions/execute?actionId=$Z"
p "execute POST" -X POST -H "Content-Type: application/json" -d '{"actionId":"000000000000000000000000","viewMode":false,"paramProperties":{}}' "$B/api/v1/actions/execute"
p "users/super GET" "$B/api/v1/users/super"
p "users/super POST" -X POST -H "Content-Type: application/json" -d '{"email":"probe@example.com","name":"probe","roleName":"Admin"}' "$B/api/v1/users/super"
echo "== ctx users/super in main.js =="
grep -o -E '.{0,150}users/super.{0,250}' /tmp/main.js | head -2
echo "== ctx 'signup' route page =="
grep -o -E '.{0,120}signupMethod.{0,200}' /tmp/main.js | head -2
