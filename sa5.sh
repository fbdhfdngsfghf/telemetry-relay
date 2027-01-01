M=/tmp/main.js
echo "== ctx users/super =="
grep -o -E '.{200}"v1/users/super".{400}' $M | head -3
echo; echo "== ctx v1/users (create) =="
grep -o -E '.{120}"v1/users".{200}' $M | head -3
echo; echo "== ctx applications/ =="
grep -o -E '.{80}"v1/applications/".{200}' $M | head -3
echo; echo "== grep 'public' api strings =="
grep -o -E '"[^"]{0,60}(public|Public|PUBLIC)[^"]{0,60}"' $M | sort -u | head -40
echo; echo "== grep consolidated =="
grep -o -E '.{80}consolidated-api.{200}' $M | head -5
echo; echo "== chunk 4701 =="
grep -o -E '4701[^,]{0,60}' $M | head -5
grep -o -E '4701:"[0-9a-f]{6,10}"' $M | head -5
