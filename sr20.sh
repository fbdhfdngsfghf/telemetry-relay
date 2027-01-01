#!/bin/bash
echo "=== port scan 10.17.0.10 ==="
ruby -e '
require "socket"; require "timeout"
[22,80,443,3306,5432,6379,8080,9000].each do |p|
  begin; Timeout.timeout(1.5){ s=TCPSocket.new("10.17.0.10",p); s.close; puts "open #{p}" }; rescue; end
end'
cat > /tmp/mq.rb <<'RUBY'
require "socket"; require "digest/sha1"; require "timeout"
HOST="10.17.0.10"; PORT=3306; USER="root"; PASS=ENV["MQPASS"]
def rp(s)
  h=s.read(4); return nil unless h && h.size==4
  len=h[0].ord|(h[1].ord<<8)|(h[2].ord<<16)
  [s.read(len), h[3].ord]
end
def wp(s,payload,seq)
  len=payload.bytesize
  s.write([len&0xff,(len>>8)&0xff,(len>>16)&0xff,seq].pack("C4")+payload)
end
def lenenc_str(p)
  b=p.getbyte(0)
  if b==0xfb; return [nil,1]
  elsif b==0xfc; l=p.getbyte(1)|(p.getbyte(2)<<8); [p.byteslice(3,l),3+l]
  elsif b==0xfd; l=p.getbyte(1)|(p.getbyte(2)<<8)|(p.getbyte(3)<<16); [p.byteslice(4,l),4+l]
  elsif b==0xfe; l=p.byteslice(1,8).unpack1("Q<"); [p.byteslice(9,l),9+l]
  else [p.byteslice(1,b),1+b]
  end
end
def parse_row(p, n)
  out=[]; off=0
  n.times do
    v,adv=lenenc_str(p.byteslice(off,p.bytesize-off)); off+=adv; out<<v
  end
  out
end
s=nil
begin
Timeout.timeout(8){ s=TCPSocket.new(HOST,PORT) } ; rescue => e; puts "CONN ERR #{e}"; exit(1); end
pkt,seq=rp(s)
pos=0
proto=pkt.getbyte(0); pos=1
sv_end=pkt.index("\0",pos); sv=pkt.byteslice(pos,sv_end-pos); pos=sv_end+1
cid=pkt.byteslice(pos,4).unpack1("V"); pos+=4
seed1=pkt.byteslice(pos,8); pos+=8
pos+=1
cap1=pkt.byteslice(pos,2).unpack1("v"); pos+=2
pos+=1 # charset
pos+=2 # status
cap2=pkt.byteslice(pos,2).unpack1("v"); pos+=2
alen=pkt.getbyte(pos); pos+=1
pos+=10
seed2=pkt.byteslice(pos, alen-8 > 13 ? alen-8-1 : 12); pos+= (alen-8>13 ? alen-8 : 13)
plugin=pkt.byteslice(pos, pkt.bytesize-pos).to_s.sub(/\0.*/,"")
puts "server=#{sv} plugin=#{plugin} alen=#{alen}"
seed=(seed1+seed2)[0,20]
sha1=->(x){ Digest::SHA1.digest(x) }
scramble = sha1.call(PASS) 
scramble = scramble.bytes.zip(sha1.call(seed + sha1.call(sha1.call(PASS))).bytes).map{|a,b| a^b}.pack("C*")
caps = 0x00000001 | 0x00000004 | 0x00000200 | 0x00008000 | 0x00080000
resp = [caps].pack("V") + [16777216].pack("V") + [33].pack("C") + ("\0"*23) + USER + "\0" + [20].pack("C") + scramble + plugin + "\0"
wp(s,resp,1)
pkt,seq=rp(s)
b=pkt.getbyte(0)
if b==0x00
  puts "AUTH OK"
elsif b==0xff
  puts "AUTH FAIL: #{pkt.byteslice(3,pkt.bytesize-3)}"
  exit(1)
elsif b==0xfe
  puts "AUTH SWITCH: #{pkt.inspect}"
  exit(1)
else
  puts "AUTH UNKNOWN: #{pkt.inspect}"; exit(1)
end
def q(s,sql)
  wp(s,"\x03"+sql,0)
  pkt,seq=rp(s)
  b=pkt.getbyte(0)
  if b==0xff
    return ["ERR", [pkt.byteslice(3,pkt.bytesize-3)]]
  end
  cnt=pkt.getbyte(0) # lenenc small
  n= if cnt==0xfc then pkt.getbyte(1)|(pkt.getbyte(2)<<8) else cnt end
  n.times { rp(s) }
  rp(s) # EOF
  rows=[]
  loop do
    p,= rp(s); break if p.nil?
    bb=p.getbyte(0)
    break if bb==0xfe && p.bytesize<9
    break if bb==0x00 && p.bytesize>1 && false
    rows << parse_row(p,n)
  end
  [s, rows]
end
p q(s,"SELECT VERSION(), USER(), @@hostname, @@port")[1]
p q(s,"SHOW DATABASES")[1]
p q(s,"SHOW GRANTS")[1]
p q(s,"SELECT @@plugin_dir, @@secure_file_priv, @@datadir")[1]
p q(s,"SHOW VARIABLES LIKE 'general_log%'")[1]
p q(s,"SELECT user,host,plugin FROM mysql.user")[1]
p q(s,"SELECT COUNT(*) FROM yourls.yourls_url")[1]
p q(s,"SELECT option_name, LEFT(option_value,120) FROM yourls.yourls_options WHERE option_name NOT LIKE 'yourls_plugin%' LIMIT 40")[1]
p q(s,"SELECT table_schema,table_name,table_rows FROM information_schema.tables WHERE table_schema NOT IN ('information_schema','performance_schema','mysql','sys') LIMIT 60")[1]
RUBY
echo "=== mysql connect 10.17.0.10 ==="
MQPASS='35TcxkCT6B35cKKt' ruby /tmp/mq.rb
