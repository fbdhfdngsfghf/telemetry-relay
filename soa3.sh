#!/bin/bash
echo "=== metadata ==="
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/name; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/zone; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/network-interfaces/?recursive=true; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/project/project-id; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/service-accounts/default/email; echo
curl -s -m 3 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/service-accounts/default/scopes; echo
echo "=== DNS ==="
for h in db redis billing-dev-api.farmacloud.io gateway.farmacloud.io postgres redis.prod.svc.cluster.local getlago.c.farmacloud.internal; do printf '%-45s ' $h; getent hosts $h | head -1; echo; done
echo "=== reach prod VPC ==="
for t in 10.17.0.75:443 10.17.0.35:10255 10.17.0.10:3306 10.17.0.13:80 10.64.6.7:80 10.146.128.2:5432; do h=${t%:*}; p=${t#*:}; timeout 3 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null && echo "$t OPEN" || echo "$t closed"; done
echo "=== dev db local ==="
getent hosts db; PGPASSWORD=mip5Nm8P7UVCpEmh timeout 10 psql -h db -U lago -d lago -Atc "select current_user,version();" 2>&1 | head -3
echo "=== dev container ip/route ==="
cat /proc/net/route 2>/dev/null | head -5
