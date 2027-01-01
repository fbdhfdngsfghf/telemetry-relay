cat > /tmp/r8.rb <<'RB'
require "socket"
require "timeout"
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
# 1. classify all db0 keys
cur = "0"; pref = Hash.new(0); samples = Hash.new { |h,k| h[k] = [] }
loop do
  r = cmd(s, "SCAN", cur, "COUNT", 2000)
  cur = r[0]; r[1].each do |k|
    p = k.include?(":") ? k.split(":", 2)[0] : k[0, 12]
    pref[p] += 1
    samples[p] << k if samples[p].size < 3
  end
  break if cur == "0"
end
puts "=== db0 distinct prefixes (top 40)"
pref.sort_by { |k, v| -v }.first(40).each { |k, v| puts "#{v}\t#{k}" }
puts "=== samples for interesting prefixes"
["oauth", "client_credentials_permissions", "route-coreback-api-v1-organization", "def50200"].each do |p|
  samples.each do |k, arr|
    if k.start_with?(p)
      puts "PREFIX #{k} (#{pref[k]}) samples=#{arr.inspect}"
      arr.first(2).each do |kk|
        t = cmd(s, "TYPE", kk)
        v = t == "string" ? cmd(s, "GET", kk).to_s : nil
        puts "  KEY #{kk} type=#{t} ttl=#{cmd(s,'TTL',kk)} len=#{v ? v.bytesize : -1}"
        puts "  VAL #{v.inspect[0, 1200]}" if v
        if t != "string"
          puts "  KEYS #{cmd(s, 'KEYS', kk + '*').inspect[0,300]} keys? " 
          puts "  LRANGE #{cmd(s,'LRANGE',kk,'0','5').inspect[0,500]}" if t == 'list'
          puts "  HGETALL #{cmd(s,'HGETALL',kk).inspect[0,800]}" if t == 'hash'
          puts "  SMEMBERS #{cmd(s,'SMEMBERS',kk).inspect[0,800]}" if t == 'set'
        end
      end
    end
  end
end
# 2. db1
puts "=== db1"
p cmd(s, "SELECT", "1")
puts "dbsize=#{cmd(s,'DBSIZE')}"
ks = cmd(s, "KEYS", "*")
puts "keys=#{ks.inspect[0,800]}"
(ks || []).first(5).each do |kk|
  t = cmd(s, "TYPE", kk)
  puts "KEY #{kk} type=#{t} ttl=#{cmd(s,'TTL',kk)}"
  if t == 'string'
    v = cmd(s, "GET", kk).to_s
    puts "  len=#{v.bytesize} val=#{v.inspect[0,600]}"
  end
end
s.close
RB
ruby /tmp/r8.rb
