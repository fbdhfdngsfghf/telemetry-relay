echo "== id =="; id; hostname; date -u; echo "== redis ping =="; (exec 3<>/dev/tcp/10.235.174.131/6379 && printf "PING\r\n" >&3 && head -c 20 <&3) 2>&1
