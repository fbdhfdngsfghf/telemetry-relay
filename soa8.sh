#!/bin/bash
cat > /tmp/scan.rb <<'RB'
require "socket"; require "timeout"
ports=[22,80,443,2375,2376,5432,5433,6379,8080,8000,3000,9000,9090,10250,10255,3306,6443,9200,5000,25,1025,15672,5672,8500,8200,4646]
hosts=%w[10.17.0.10 10.17.0.13 10.17.0.75 10.17.0.35 10.17.0.4]
hosts.each do |h|
  open=[]
  ths = ports.map do |p|
    Thread.new do
      begin
        Timeout.timeout(1.5){ s=TCPSocket.new(h,p); s.close; open << p }
      rescue
      end
    end
  end
  ths.each(&:join)
  puts "#{h}: #{open.sort.join(',')}"
end
# subnet sweep for alive hosts on 443/22/80/10255/3306/6379
found={}
(1..30).each do |i|
  h="10.17.0.#{i}"
  [22,443,80,10255,3306,6379,10250].each do |p|
    begin
      Timeout.timeout(0.8){ s=TCPSocket.new(h,p); s.close; (found[h] ||= []) << p }
    rescue
    end
  end
end
found.keys.sort_by{|k| k.split(".").last.to_i}.each{|k| puts "#{k}: #{found[k].sort.join(',')}"}
RB
ruby /tmp/scan.rb 2>&1
