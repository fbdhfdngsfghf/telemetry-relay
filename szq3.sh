echo "=== billingapi pods detail ==="
for n in 10.17.0.35 10.17.0.98; do
 curl -s -m 5 "http://$n:10255/pods" -o /tmp/p_$n.json
 ruby -rjson -e '
d=JSON.parse(File.read("/tmp/p_'"$n"'.json"))
d["items"].each do |p|
  n=p["metadata"]["name"]
  next unless n.include?("billingapi")
  puts "POD #{n} ip=#{p["status"]["podIP"]} phase=#{p["status"]["phase"]} node=#{p["spec"]["nodeName"]}"
  p["spec"]["containers"].each{|c| puts "  C #{c["name"]} ports=#{c["ports"].inspect} image=#{c["image"].to_s[0,80]}"}
  p["status"].get("containerStatuses",[]).each{|s| puts "  S #{s["name"]} ready=#{s["ready"]} restarts=#{s["restartCount"]} state=#{s["state"].inspect[0,150]}"}
end' 2>&1 | head -40
done
echo "=== probe pod ports ==="
for t in 10.64.13.24:80 10.64.13.24:443 10.64.13.24:3000 10.64.6.49:80 10.64.6.49:443 10.64.6.49:3000; do h=${t%:*}; p=${t#*:}; timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null && echo "$t OPEN" || echo "$t closed"; done
for ip in 10.64.13.24 10.64.6.49; do
  echo "-- $ip:80 --"; curl -s -m 6 -o /tmp/x -w "code=%{http_code} t=%{time_total}\n" "http://$ip:80/"; head -c 300 /tmp/x 2>/dev/null; echo
done
echo "=== check podIP from json ==="
for n in 10.17.0.35 10.17.0.98; do grep -o '"podIP":"[0-9.]*"' /tmp/p_$n.json | sort -u | head -20; done
