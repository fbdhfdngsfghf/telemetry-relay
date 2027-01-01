PC=http://10.108.200.210
echo "== pc root"; curl -s -m 10 -i $PC/ | head -25
echo "== pc /api/v1/products/x"; curl -s -m 10 -i $PC/api/v1/products/x | head -25
echo "== pc /api/v1/products"; curl -s -m 10 -i "$PC/api/v1/products" | head -25
echo "== pc /api/v1/products/search"; curl -s -m 10 -i "$PC/api/v1/products/search?q=ibuprofeno" | head -25
echo "== pc /api/v1/product-data"; curl -s -m 10 -i "$PC/api/v1/products/796528c7-04fd-4694-a486-e2d7ca8b9384" | head -25
echo "== meili root"; curl -s -m 10 -i http://10.108.198.238:7700/ | head -20
echo "== meili indexes"; curl -s -m 10 -i http://10.108.198.238:7700/indexes | head -20
echo "== meili health"; curl -s -m 10 -i http://10.108.198.238:7700/health | head -10
echo "== mcp pod openai"; curl -s -m 10 -i http://10.64.9.13:8080/health | head -10
echo "== mcp via svc"; curl -s -m 10 -i http://10.108.199.101:8080/.well-known/oauth-protected-resource | head -12
