echo "== id/date"; id; hostname; date -u
echo "== dns"
for h in productcloud productcloud.prod.svc.cluster.local mcp-productcloud mcp-productcloud.prod.svc.cluster.local meilisearch meilisearch-productcloud redis.prod.svc.cluster.local; do printf "%s -> " "$h"; (getent hosts $h || echo NO) | head -2; done
echo "== pc root"
curl -s -m 10 -i http://productcloud/ | head -30
echo "== pc GET products/x"
curl -s -m 10 -i http://productcloud/api/v1/products/x | head -20
echo "== pc GET products list"
curl -s -m 10 -i "http://productcloud/api/v1/products?limit=1" | head -20
echo "== pc search"
curl -s -m 10 -i "http://productcloud/api/v1/products/search?q=ibuprofeno" | head -20
echo "== mcp pod health"
curl -s -m 10 -i http://mcp-productcloud:8080/ | head -20
echo "== mcp well-known"
curl -s -m 10 -i http://mcp-productcloud:8080/.well-known/oauth-protected-resource | head -20
