#!/bin/bash
TOK=$(curl -s -m 8 -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
REPO=farmacloud/accountsbackend-php
IDX=sha256:9e4aaaa36c8e958e240765870aec54b34f212668dfbc83b12901d57c1886969f
curl -s -m 20 -H "Authorization: Bearer $TOK" -H "Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json" "https://eu.gcr.io/v2/$REPO/manifests/$IDX" > /tmp/idx.json
head -c 1200 /tmp/idx.json; echo
M=$(ruby -rjson -e 'j=JSON.parse(File.read("/tmp/idx.json")); ms=j["manifests"]||[]; x=ms.find{|m| (m.dig("platform","architecture")=="amd64")} || ms.first; puts x["digest"]')
echo "amd64 manifest=$M"
curl -s -m 20 -H "Authorization: Bearer $TOK" -H "Accept: application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json" "https://eu.gcr.io/v2/$REPO/manifests/$M" > /tmp/man.json
head -c 800 /tmp/man.json; echo
ruby -rjson -e 'j=JSON.parse(File.read("/tmp/man.json")); (j["layers"]||[]).each{|l| puts "layer #{l["digest"]} #{l["size"]}"}'
ruby -rjson -e 'j=JSON.parse(File.read("/tmp/man.json")); puts "CFG=" + j["config"]["digest"].to_s' > /tmp/cfg.txt
cat /tmp/cfg.txt
mkdir -p /tmp/ab && cd /tmp/ab
ruby -rjson -e 'j=JSON.parse(File.read("/tmp/man.json")); (j["layers"]||[]).each{|l| puts l["digest"]}' > /tmp/layers.txt
i=0
while read -r d; do
  i=$((i+1))
  echo "fetch layer $i $d"
  curl -sL -m 90 -H "Authorization: Bearer $TOK" "https://eu.gcr.io/v2/$REPO/blobs/$d" -o /tmp/layer_$i.tgz
  ls -la /tmp/layer_$i.tgz
  tar -xzf /tmp/layer_$i.tgz -C /tmp/ab 2>/dev/null
  rm -f /tmp/layer_$i.tgz
done < /tmp/layers.txt
echo "== extracted size =="; du -sh /tmp/ab
echo "== top dirs =="; ls /tmp/ab | head -30
