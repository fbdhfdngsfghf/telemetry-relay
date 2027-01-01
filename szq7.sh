echo A
ruby -e 'puts "ruby #{RUBY_VERSION}"'
cat > /tmp/scan2.rb <<'RB'
require "socket"
hosts = ["10.17.0.75","10.17.0.10","10.17.0.13","10.17.0.35"]
ports = [80,443,3306,5432,6379]
res=[]
hosts.each{|h| ports.each{|p| begin; s=Socket.tcp(h,p,connect_timeout:0.5); res<<"#{h}:#{p}"; s.close; rescue=>e; end}}
puts res.inspect
puts "done2"
RB
echo B
timeout 60 ruby /tmp/scan2.rb
echo C
