#!/bin/bash
echo "== web tree =="; ls -la /tmp/ab/web | head -40
echo "== grep cpay =="
timeout 90 grep -rIl -i 'cpay' /tmp/ab/web /tmp/ab/etc /tmp/ab/root /tmp/ab/var /tmp/ab/opt 2>/dev/null | head -40
echo "== grep credencial (word) =="
timeout 60 grep -rIl -i 'credencial' /tmp/ab/web 2>/dev/null | head -20
echo "== cpay context =="
timeout 90 grep -rIn -i 'cpay' /tmp/ab/web 2>/dev/null | head -40 | cut -c1-300
echo "== find env/config files =="
find /tmp/ab -maxdepth 4 -name '.env*' -o -maxdepth 4 -name '*.env' 2>/dev/null | head -20
ls -la /tmp/ab/var/www 2>/dev/null | head
ls /tmp/ab/usr/src 2>/dev/null | head
