echo "== resolv"; cat /etc/resolv.conf
echo "== dns via 10.64.0.27"
ruby -rresolv -e '
d=Resolv::DNS.new(:nameserver=>["10.64.0.27"])
%w[productcloud productcloud.prod.svc.cluster.local mcp-productcloud.prod.svc.cluster.local redis.prod.svc.cluster.local meilisearch.meilisearch.svc.cluster.local meilisearch.prod.svc.cluster.local].each do |h|
  begin
    a=d.getaddresses(h).map(&:to_s)
    puts "#{h} -> #{a.join(",")}"
  rescue => e
    puts "#{h} ERR #{e.class}"
  end
end
'
echo "== curl productcloud svc 80 via ip (resolve later)"
echo "== curl mcp pod 10.64.9.13:8080"
curl -s -m 10 -i http://10.64.9.13:8080/ | head -20
echo "== mcp well-known"
curl -s -m 10 -i http://10.64.9.13:8080/.well-known/oauth-protected-resource | head -20
