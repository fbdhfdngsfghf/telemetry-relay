B=http://10.17.0.13
echo "== dns relk/redis =="
for n in relk relk.c.farmacloud.internal relk.fluentd-system.svc.cluster.local redis.prod redis.prod.c.farmacloud.internal redis.c.farmacloud.internal; do echo -n "$n -> "; getent hosts $n | head -2; echo; done
echo "== consolidated view grep =="
curl -s -m 10 "$B/api/v1/consolidated-api/view" -o /tmp/cv.json; wc -c /tmp/cv.json; grep -o -i -E "admin[^\"]{0,60}|hash[^\"]{0,80}|domain[^\"]{0,60}" /tmp/cv.json | head -20
echo "== index version =="
curl -s -m 10 $B/ -o /tmp/idx.html; grep -o "appVersion:{[^}]*}" /tmp/idx.html | head -3; grep -o "static/js/[A-Za-z0-9._-]*\.js" /tmp/idx.html | sort -u | head -30
echo "== fetch viewer chunk & main =="
curl -s -m 20 $B/static/js/AppViewer.0e621427.chunk.js -o /tmp/av.js -w "av %{http_code} %{size_download}\n"
curl -s -m 30 $B/static/js/main.9e0004f8.js -o /tmp/main.js -w "main %{http_code} %{size_download}\n"
echo "== grep endpoints in viewer =="
grep -o -E '"/api/v1/[^"]{0,80}' /tmp/av.js | sort -u | head -40
grep -o -E 'api/v1/[A-Za-z0-9/_{}.?=&-]{3,80}' /tmp/av.js | sort -u | head -60
echo "== grep signup/super in main =="
grep -o -E 'api/v1/[A-Za-z0-9/_{}.?=&-]{0,60}' /tmp/main.js | sort -u | grep -i -E "user|sign|login|public|action|application" | head -60
