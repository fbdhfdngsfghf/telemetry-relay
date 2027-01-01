#!/bin/bash
TOK=$(curl -s -m 8 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
ACCEPT="application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json"
for REPO in gateway-php coreback-php profileapi-php marketplaceapi-php billingapi-php productcloud-php bucketapi-php itmanager-php gatewaytrace-php; do
  echo "######## $REPO"
  curl -s -m 20 -H "Authorization: Bearer $TOK" "https://eu.gcr.io/v2/farmacloud/$REPO/tags/list" > /tmp/t.json
  D=$(ruby -rjson -e 'j=JSON.parse(File.read("/tmp/t.json")); m=j["manifest"]||{}; ks=m.keys.select{|k| (m[k]["tag"]||[]).include?("prod")}; k=(ks.max_by{|x| m[x]["timeUploadedMs"].to_i}) || m.keys.max_by{|x| m[x]["timeUploadedMs"].to_i}; puts k' 2>/dev/null)
  echo "prod digest=$D"
  curl -s -m 20 -H "Authorization: Bearer $TOK" -H "Accept: $ACCEPT" "https://eu.gcr.io/v2/farmacloud/$REPO/manifests/$D" > /tmp/m1.json
  MT=$(ruby -rjson -e 'puts JSON.parse(File.read("/tmp/m1.json"))["mediaType"]' 2>/dev/null)
  echo "mediaType=$MT"
  if echo "$MT" | grep -q index; then
    M=$(ruby -rjson -e 'j=JSON.parse(File.read("/tmp/m1.json")); ms=j["manifests"]||[]; x=ms.find{|m| (m.dig("platform","architecture")=="amd64")} || ms.first; puts x["digest"]')
    curl -s -m 20 -H "Authorization: Bearer $TOK" -H "Accept: $ACCEPT" "https://eu.gcr.io/v2/farmacloud/$REPO/manifests/$M" > /tmp/m2.json
  else
    cp /tmp/m1.json /tmp/m2.json
  fi
  CFG=$(ruby -rjson -e 'j=JSON.parse(File.read("/tmp/m2.json")); puts j["config"]["digest"]; STDOUT.puts "LAYERS=" + ((j["layers"]||[]).map{|l| l["size"].to_i}.sum/1048576).to_s + "MB"')
  echo "$CFG"
  CD=$(echo "$CFG" | head -1)
  curl -s -m 20 -H "Authorization: Bearer $TOK" "https://eu.gcr.io/v2/farmacloud/$REPO/blobs/$CD" > /tmp/cfg.json
  ruby -rjson -e 'j=JSON.parse(File.read("/tmp/cfg.json")); e=(j["config"]||{})["Env"]||[]; puts "ENV_COUNT=#{e.size}"; e.each{|x| puts "  "+x[0,300]}' 2>/dev/null | head -40
done
