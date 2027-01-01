echo "== id =="; id; hostname; date -u
echo "== appsmith 80 =="; curl -s -m 10 -o /tmp/a80.html -w "code=%{http_code} size=%{size_download} ct=%{content_type}\n" http://10.17.0.13/
head -c 500 /tmp/a80.html; echo
echo "== appsmith 443 =="; curl -sk -m 10 -D /tmp/a443.h -o /tmp/a443.html -w "code=%{http_code} size=%{size_download} ct=%{content_type}\n" https://10.17.0.13/
head -5 /tmp/a443.h; head -c 500 /tmp/a443.html; echo
echo "== appsmith 443 host header =="; curl -sk -m 10 -H "Host: appsmith.farmacloud.io" -o /tmp/a443b.html -w "code=%{http_code} size=%{size_download}\n" https://10.17.0.13/
echo "== caddy 2019 =="; curl -s -m 8 -D - -o /tmp/c2019.txt http://10.17.0.13:2019/config/ | head -20; head -c 800 /tmp/c2019.txt; echo
echo "== ports via bash =="; for p in 80 443 2019 8080 9000 3000; do (timeout 3 bash -c "echo > /dev/tcp/10.17.0.13/$p" 2>/dev/null && echo "open $p") || echo "closed/filtered $p"; done
