echo "== meili pod"; curl -s -m 8 -i http://10.64.3.2:7700/health | head -10; echo
echo "== meili indexes (no auth)"; curl -s -m 8 -i http://10.64.3.2:7700/indexes | head -25
echo "== pc pod 10.64.4.2:80 root"; curl -s -m 8 -i http://10.64.4.2/ | head -20
echo "== pc pod 10.64.4.2:80 api products/x"; curl -s -m 8 -i http://10.64.4.2/api/v1/products/x | head -20
echo "== pc pod 10.64.5.3:80 api products"; curl -s -m 8 -i http://10.64.5.3/api/v1/products | head -20
echo "== mcp svc svcname via 10.108.199.101 port 8080 health"; curl -s -m 8 -i http://10.108.199.101:8080/health | head -8
echo "== try productcloud via k8s svc name in /etc/hosts?"; grep -i prod /etc/hosts | head
echo "== tcp check node ports"; (echo > /dev/tcp/10.64.4.2/80) 2>&1 && echo tcp80ok || echo tcp80no
