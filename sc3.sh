cat > /tmp/r9.rb <<'RB'
require "socket"
s = TCPSocket.new("10.235.174.131", 6379)
def rr(s)
  line = s.gets; return nil if line.nil?; t = line[0]; v = line[1..].strip
  case t
  when "+" then v
  when "-" then "ERR:#{v}"
  when ":" then v.to_i
  when "$"; n = v.to_i; return nil if n < 0; s.read(n + 2)[0, n]
  when "*"; n = v.to_i; a = []; n.times { a << rr(s) }; a
  end
end
def cmd(s, *a)
  s.write("*#{a.size}\r\n" + a.map { |x| "$#{x.to_s.bytesize}\r\n#{x}\r\n" }.join)
  rr(s)
end
def scan(s, pat)
  cur = "0"; out = []
  loop do
    r = cmd(s, "SCAN", cur, "MATCH", pat, "COUNT", 2000)
    cur = r[0]; out.concat(r[1])
    break if cur == "0"
  end
  out
end
puts "== route-coreback sample"
ks = scan(s, "route-coreback*")
puts "count=#{ks.size} e.g. #{ks.first(3).inspect}"
if ks[0]
  v = cmd(s, "GET", ks[0]).to_s
  puts "len=#{v.bytesize} ttl=#{cmd(s,'TTL',ks[0])}"
  puts v[0, 3000]
end
puts
puts "== route-market"
r = scan(s, "route-market*"); puts "#{r.size} #{r.first(2).inspect}"
puts cmd(s,"GET",r[0]).to_s[0,300] if r[0]
puts "== route-profile"
r = scan(s, "route-profile*"); puts "#{r.size} #{r.first(2).inspect}"
puts cmd(s,"GET",r[0]).to_s[0,300] if r[0]
puts "== gateway keys"
r = scan(s, "gateway*"); puts r.inspect
r.first(6).each { |k| v=cmd(s,"GET",k).to_s; puts "KEY #{k} type=#{cmd(s,'TYPE',k)} ttl=#{cmd(s,'TTL',k)} len=#{v.bytesize} VAL=#{v[0,400].inspect}" }
puts "== topbar"
r = scan(s, "*topbar*"); puts r.inspect
r.first(8).each { |k| v=cmd(s,"GET",k).to_s; puts "KEY #{k} ttl=#{cmd(s,'TTL',k)} len=#{v.bytesize} VAL=#{v[0,300].inspect}" }
puts "== domain_relation"
r = scan(s, "domain_relation*"); puts r.inspect
r.each { |k| v=cmd(s,"GET",k).to_s; puts "KEY #{k} ttl=#{cmd(s,'TTL',k)} len=#{v.bytesize} VAL=#{v[0,300].inspect}" }
puts "== long_lived / generated / rate-limit / feature_flag / client_custom"
%w[long_lived* generated* rate-limit* feature_flag* client_custom*].each do |p|
  r = scan(s, p); puts "#{p} => #{r.inspect}"
  r.first(5).each { |k| v=cmd(s,"GET",k).to_s; puts "  KEY #{k} ttl=#{cmd(s,'TTL',k)} len=#{v.bytesize} VAL=#{v[0,200].inspect}" }
end
puts "== client names from client_credentials_permissions"
ks = scan(s, "client_credentials_permissions:*")
cn = Hash.new(0); perms = Hash.new(0)
ks.each do |k|
  parts = k.split(":")
  cn[parts[1]] += 1
  perms[parts[-1]] += 1
end
puts "clients=#{cn.sort_by{|a,b|-b}.inspect[0,2000]}"
puts "perm_variants=#{perms.inspect[0,1000]}"
puts "== oauth key patterns"
oks = scan(s, "oauth*")
pat = Hash.new(0)
oks.each { |k| pat[k.split(":")[0..1].join(":")] += 1 }
puts pat.inspect
puts "sample oauth non-revoked:"
oks.reject { |k| k.include?("revoked") }.first(10).each { |k| v=cmd(s,"GET",k).to_s; puts "  KEY #{k} ttl=#{cmd(s,'TTL',k)} len=#{v.bytesize} VAL=#{v[0,300].inspect}" }
s.close
RB
ruby /tmp/r9.rb
