#!/bin/bash
echo "=== host ==="; hostname; id
echo "=== reach yourls pod 10.64.13.16 ==="
timeout 5 bash -c 'echo > /dev/tcp/10.64.13.16/80' && echo "pod80 OPEN" || echo "pod80 closed"
timeout 5 curl -s -o /dev/null -w "pod80 http=%{http_code}\n" http://10.64.13.16/ || echo "pod80 curl fail"
timeout 5 curl -s -m 5 "http://10.64.13.16/admin/index.php" | head -c 300; echo
echo "=== getent ==="
getent hosts mariadb-yourls || echo "no mariadb-yourls"
getent hosts yourls || echo "no yourls"
cat /etc/resolv.conf
echo "=== scan 3306 ==="
ruby -e '
require "socket"; require "timeout"
ips=[]
(1..254).each{|i| ips << "10.146.128.#{i}"}
(1..254).each{|i| ips << "10.64.13.#{i}"}
(1..20).each{|i| ips << "10.17.0.#{i}"}
found=[]
ips.each_slice(64) do |slice|
  ths=slice.map{|ip| Thread.new{ begin; Timeout.timeout(1.2){ s=TCPSocket.new(ip,3306); s.close; found << ip } rescue nil; end }}
  ths.each(&:join)
end
puts "3306 open: #{found.sort.join(",")}"
'
