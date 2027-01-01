cat > /tmp/r3.rb <<'RB'
require "socket"
require "timeout"
H="10.235.174.131"; P=6379
def read_reply(s)
  line = s.gets
  return nil if line.nil?
  t = line[0]; v = line[1..].strip
  case t
  when "+" then return v
  when "-" then return "ERR:#{v}"
  when ":" then return v.to_i
  when "$"
    n = v.to_i
    return nil if n < 0
    data = s.read(n + 2)
    return data[0, n]
  when "*"
    n = v.to_i
    arr = []
    n.times { arr << read_reply(s) }
    return arr
  else
    return line.strip
  end
end
def cmd(s, *args)
  s.write("*#{args.size}\r\n" + args.map { |a| "$#{a.to_s.bytesize}\r\n#{a}\r\n" }.join)
  read_reply(s)
end
Timeout.timeout(60) do
  s = TCPSocket.new(H, P)
  puts cmd(s, "PING").inspect
  ks = cmd(s, "INFO", "keyspace")
  puts ks.to_s.gsub("\r\n", " | ")[0, 400]
  cur = "0"; keys = []; 
  6.times do
    r = cmd(s, "SCAN", cur, "COUNT", "1000")
    cur = r[0]; keys.concat(r[1] || [])
    break if cur == "0"
  end
  puts "sampled=#{keys.size}"
  pref = Hash.new(0)
  keys.each { |k| pref[k.split(/[:\|]/).first(1).join] += 1 }
  pref.sort_by { |_, v| -v }.first(30).each { |k, v| puts "PREFIX #{k.inspect} #{v}" }
  sample = keys.first(12)
  sample.each do |k|
    t = cmd(s, "TYPE", k); ttl = cmd(s, "TTL", k)
    val = t == "string" ? cmd(s, "GET", k) : (t == "hash" ? cmd(s, "HGETALL", k).to_s : (t == "set" ? cmd(s, "SMEMBERS", k).to_s : (t == "list" ? cmd(s, "LRANGE", k, "0", "2").to_s : "")))
    puts "KEY #{k} type=#{t} ttl=#{ttl} val=#{val.to_s[0, 400].gsub("\n", " ").inspect}"
  end
  s.close
end
RB
timeout 50 ruby /tmp/r3.rb
