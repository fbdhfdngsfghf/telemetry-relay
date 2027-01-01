#!/bin/bash
cat > /tmp/m.rb <<'RB'
require "socket"; require "digest/sha1"
class My
  attr_reader :s
  def initialize(host,port,user,pass)
    @s=TCPSocket.new(host,port)
    pkt,=rp; pos=1; e=pkt.index("\0",pos); @sv=pkt.byteslice(pos,e-pos); pos=e+1; pos+=4
    seed1=pkt.byteslice(pos,8); pos+=8; pos+=1; pos+=2; pos+=1; pos+=2; pos+=2
    alen=pkt.getbyte(pos); pos+=1; pos+=10
    seed2=pkt.byteslice(pos,12); pos+=13; plugin=pkt.byteslice(pos,pkt.bytesize-pos).to_s.sub(/\0.*/,"")
    seed=(seed1+seed2)[0,20]
    h1=Digest::SHA1.digest(pass); h2=Digest::SHA1.digest(seed+Digest::SHA1.digest(h1))
    scr=h1.bytes.zip(h2.bytes).map{|a,b| a^b}.pack("C*")
    caps=0x00000001|0x00000004|0x00000200|0x00008000|0x00080000
    wp([caps].pack("V")+[16777216].pack("V")+[33].pack("C")+("\0"*23)+user+"\0"+[20].pack("C")+scr+plugin+"\0",1)
    pkt,=rp
    raise "AUTH FAIL #{pkt.inspect}" unless pkt.getbyte(0)==0
    @sv
  end
  def rp
    h=@s.read(4); return nil unless h && h.size==4
    len=h[0].ord|(h[1].ord<<8)|(h[2].ord<<16); [@s.read(len), h[3].ord]
  end
  def wp(p,seq); len=p.bytesize; @s.write([len&0xff,(len>>8)&0xff,(len>>16)&0xff,seq].pack("C4")+p); end
  def lenenc_str(p)
    b=p.getbyte(0)
    if b==0xfb; [nil,1]
    elsif b==0xfc; l=p.getbyte(1)|(p.getbyte(2)<<8); [p.byteslice(3,l),3+l]
    elsif b==0xfd; l=p.getbyte(1)|(p.getbyte(2)<<8)|(p.getbyte(3)<<16); [p.byteslice(4,l),4+l]
    elsif b==0xfe; l=p.byteslice(1,8).unpack1("Q<"); [p.byteslice(9,l),9+l]
    else [p.byteslice(1,b),1+b] end
  end
  def q(sql)
    wp("\x03"+sql,0)
    pkt,=rp
    loop do
      b0=pkt.getbyte(0)
      if b0==0xff; return [["ERR", pkt.byteslice(3,pkt.bytesize-3)]]; end
      if b0==0x00; return [["OK"]]; end
      n=b0; off=1; if n==0xfc; n=pkt.getbyte(1)|(pkt.getbyte(2)<<8); end
      cols=[]
      n.times{ c,_=rp; cols << (c ? c.byteslice(0,c.bytesize) : nil) }
      # EOF after columns
      eof,=rp
      rows=[]
      loop do
        p,=rp; break if p.nil?
        break if p.getbyte(0)==0xfe && p.bytesize<9
        off=0; row=[]
        n.times{ v,adv=lenenc_str(p.byteslice(off,p.bytesize-off)); off+=adv; row<<(v ? v.force_encoding("UTF-8").scrub("?") : nil) }
        rows << row
      end
      return rows
    end
  end
end
def try(label)
  r = yield
  puts "#{label} => #{r.inspect[0,1200]}"
rescue => e
  puts "#{label} !! #{e.class}: #{e.message}"
end
try("mariadb") do
  c = My.new("10.17.0.10",3306,"root","35TcxkCT6B35cKKt")
  out = []
  out << c.q("select version(),current_user(),@@hostname,@@version_compile_os,@@version_compile_machine")
  out << c.q("select @@plugin_dir,@@secure_file_priv,@@general_log,@@general_log_file,@@datadir")
  out << c.q("show grants for current_user()")
  out << c.q("select user,host,file_priv,super_priv from mysql.user limit 10")
  out
end
try("redis_prod") do
  s=TCPSocket.new("10.235.174.131",6379); s.write("PING\r\n"); s.readpartial(100)
end
try("kube_api") do
  s=TCPSocket.new("10.64.0.1",443); "connected"; s.close; "ok"
end
RB
ruby /tmp/m.rb 2>&1
echo "=== tcp checks ==="
for t in 10.235.174.131:6379 10.64.0.1:443 10.64.5.3:80 10.64.3.2:7700 10.17.0.13:80 10.17.0.35:10250; do h=${t%:*}; p=${t#*:}; timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null && echo "$t OPEN" || echo "$t closed"; done
