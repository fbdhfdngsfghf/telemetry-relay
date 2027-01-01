#!/bin/bash
TOK=$(curl -s -m 8 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
echo "which: $(which python3 ruby jq 2>/dev/null | tr '\n' ' ')"
for r in accountsbackend-php gateway-php; do
  echo "== $r tags =="
  curl -s -m 20 -H "Authorization: Bearer $TOK" "https://eu.gcr.io/v2/farmacloud/$r/tags/list" > /tmp/t_$r.json
  ruby -rjson -e 'j=JSON.parse(File.read(ARGV[0])); m=j["manifest"]||{}; ks=m.keys.sort_by{|k| m[k]["timeUploadedMs"].to_i}.last(6); ks.each{|k| puts "#{k} tags=#{m[k]["tag"].inspect} t=#{m[k]["timeUploadedMs"]} size=#{m[k]["imageSizeBytes"]}"}' /tmp/t_$r.json
done
echo "== manifest accountsbackend-php latest =="
D=$(ruby -rjson -e 'j=JSON.parse(File.read("/tmp/t_accountsbackend-php.json")); m=j["manifest"]||{}; ks=m.keys.sort_by{|k| m[k]["timeUploadedMs"].to_i}; k=ks.reverse.find{|x| (m[x]["tag"]||[]).size>0} || ks.last; puts k' )
echo "digest=$D"
curl -s -m 20 -H "Authorization: Bearer $TOK" -H "Accept: application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json" "https://eu.gcr.io/v2/farmacloud/accountsbackend-php/manifests/$D" > /tmp/man.json
head -c 1500 /tmp/man.json; echo
ruby -rjson -e 'j=JSON.parse(File.read("/tmp/man.json")); (j["layers"]||[]).each{|l| puts "layer #{l["digest"]} #{l["size"]}"}; puts "cfg #{j.digest||j.digest rescue nil}"; puts j["config"].inspect' 2>/dev/null || true
