cat > /tmp/scan.rb <<'RB'
require "socket"
hosts = (1..254).map{|i| "10.17.0.#{i}"}
ports = [22,80,443,3000,3306,5432,6379,8000,8080,8443,9000,9090,10250,10255,27017,5000]
q = Queue.new; hosts.each{|h| ports.each{|p| q << [h,p]}}
res = []; m = Mutex.new
ths = 80.times.map do
  Thread.new do
    loop do
      item = (q.pop rescue nil); break unless item
      h,p = item
      begin
        s = Socket.tcp(h, p, connect_timeout: 0.6)
        m.synchronize{ res << "#{h}:#{p}" }
        s.close
      rescue; end
    end
  end
end
ths.each(&:join)
puts res.sort
RB
timeout 200 ruby /tmp/scan.rb
echo "=== 10.17.0.75 detailed ports ==="
for p in 22 80 443 3000 3001 4000 5000 5432 6379 8000 8080 8081 8443 9000 9090 9292; do timeout 1 bash -c "exec 3<>/dev/tcp/10.17.0.75/$p" 2>/dev/null && echo "10.17.0.75:$p OPEN" || true; done
echo "=== traefik probe ==="
curl -s -m 6 -D - -H "Host: billing-api.farmacloud.io" http://10.17.0.75/health -o /tmp/t1.out | head -8; head -c 200 /tmp/t1.out; echo
curl -s -m 6 -D - -H "Host: billing-api.farmacloud.io" http://10.17.0.75/api/doc -o /tmp/t2.out | head -8; head -c 200 /tmp/t2.out; echo
curl -s -m 5 http://10.17.0.75:8080/api/rawdata -o /tmp/tr.out -w "traefik api %{http_code}\n"; head -c 200 /tmp/tr.out; echo
