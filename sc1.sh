echo "IN=$(id -un) HOST=$(hostname) PWD=$(pwd)"
date -u
echo "--- env keys"
env | grep -iE 'proxy|host' | head
echo "--- resolve redis"
getent hosts redis.prod.svc.cluster.local 2>/dev/null || cat /etc/resolv.conf | head -3
