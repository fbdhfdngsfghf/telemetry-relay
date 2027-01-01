cat > /tmp/dns.rb <<'RB'
require "resolv"
require "socket"
require "timeout"
names = ["relk.fluentd-system.svc.cluster.local", "relk", "redis.prod.svc.cluster.local"]
ips = []
%w[10.64.0.27 10.64.6.153].each do |ns|
  d = Resolv::DNS.new(nameserver_port: [[ns,53]])
  d.timeouts = 2
  names.each do |n|
    begin
      a = d.getresources(n, Resolv::DNS::Resource::IN::A).map { |r| r.address.to_s }
      puts "DNS #{ns} #{n} => #{a.inspect}"
      ips.concat(a)
    rescue => e
      puts "DNS #{ns} #{n} ERR #{e.class}: #{e.message}"
    end
  end
end
ips.uniq.each do |ip|
  begin
    Timeout.timeout(4) do
      s = TCPSocket.new(ip, 6379)
      s.write("AUTH KiCYfkWNisTxUVbnz8QX\r\n")
      puts "AUTH #{ip} => #{s.gets.inspect}"
      s.write("PING\r\n"); puts "PING => #{s.gets.inspect}"
      s.write("DBSIZE\r\n"); puts "DBSIZE => #{s.gets.inspect}"
      s.close
    end
  rescue => e
    puts "REDIS #{ip} ERR #{e.class}: #{e.message}"
  end
end
RB
timeout 30 ruby /tmp/dns.rb
