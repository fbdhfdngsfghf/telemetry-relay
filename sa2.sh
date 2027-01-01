B=http://10.17.0.13
echo "== resolv.conf =="; cat /etc/resolv.conf
echo "== getent relk =="; getent hosts relk; getent hosts relk.fluentd-system; getent hosts redis.prod
echo "== tenants/current =="; curl -s -m 10 -D - $B/api/v1/tenants/current | head -40
echo; echo "== consolidated-api/view =="; curl -s -m 10 -D - $B/api/v1/consolidated-api/view | head -60
echo; echo "== admin/env =="; curl -s -m 10 -o /tmp/e.json -w "%{http_code} %{size_download}\n" $B/api/v1/admin/env; head -c 600 /tmp/e.json
echo; echo "== version probes =="
for p in /api/v1/version /api/v1/instance/version /api/v1/appsmith/version /api/v1/health /api/v1/healthz /health /api/v1/users/me /api/v1/applications/public /api/v1/applications /api/v1/pages/public /api/v1/supervisor/status /supervisor/status /api/v1/instance /api/v1/admin/super; do
  printf "%-38s " "$p"; curl -s -m 8 -o /tmp/p.out -w "%{http_code} %{size_download}\n" $B$p; head -c 200 /tmp/p.out | tr '\n' ' '; echo
done
