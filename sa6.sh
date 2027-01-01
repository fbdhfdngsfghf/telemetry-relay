M=/tmp/main.js
echo "== chunk url template =="
grep -o -E '.{250}\.chunk\.js.{120}' $M | head -4
echo; echo "== actions/execute ctx =="
grep -o -E '.{200}"v1/actions/execute".{200}' $M | head -4
echo; echo "== viewMode ctx =="
grep -o -E '.{100}viewMode.{150}' $M | head -8
echo; echo "== try chunk 4701 fetch =="
B=http://10.17.0.13
for u in /static/js/4701.6020ac05.chunk.js /static/js/svg-icons.6020ac05.chunk.js /static/js/4701.chunk.js; do printf "%s " $u; curl -s -m 10 -o /tmp/c.out -w "%{http_code} %{size_download}\n" $B$u; head -c 200 /tmp/c.out; echo; done
