cat > /tmp/r11.rb <<'RB'
require "json"
files = Dir["/tmp/pods_*.json"]
all = []
files.each do |f|
  j = JSON.parse(File.read(f)) rescue next
  (j["items"] || []).each { |it| all << it }
end
puts "pods=#{all.size}"
ns = Hash.new(0); all.each { |p| ns[p.dig("metadata","namespace")] += 1 }
puts "namespaces=#{ns.inspect}"
puts "== pods list (ns/name/images)"
all.each do |p|
  m = p["metadata"]; sp = p["spec"]
  imgs = (sp["containers"]||[]).map { |c| c["image"] }.join(",")
  puts "#{m['namespace']}\t#{m['name']}\t#{imgs}"
end
puts "== hits for mcp/billing/redis/gateway/accounts"
all.each do |p|
  s = JSON.generate(p)
  if s =~ /mcp/i
    puts "MCP-POD #{p['metadata']['namespace']}/#{p['metadata']['name']} #{p['status']['podIP']}"
    (p.dig("spec","containers")||[]).each { |c| (c["env"]||[]).each { |e| puts "   #{c['name']} #{e['name']}=#{e['value'].to_s[0,120]}" if e['name'].to_s =~ /mcp|url|host/i } }
    puts "   match=#{s.scan(/.{0,60}mcp.{0,60}/i).first(5).inspect[0,600]}"
  end
end
puts "== services via env hostnames (svc.cluster.local)"
hosts = Hash.new(0)
all.each do |p|
  (p.dig("spec","containers")||[]).each do |c|
    (c["env"]||[]).each do |e|
      v = e["value"].to_s
      v.scan(/([a-z0-9-]+)\.([a-z0-9-]+)\.svc\.cluster\.local/) { |h, n| hosts["#{h}.#{n}"] += 1 }
    end
  end
end
puts hosts.sort_by{|k,v|-v}.first(60).map{|k,v| "#{k}(#{v})"}.join(", ")
RB
ruby /tmp/r11.rb
