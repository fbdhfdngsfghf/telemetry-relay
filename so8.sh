#!/bin/bash
echo "== InternalClientCredentials.php =="; cat /tmp/ab/web/src/Api/Infrastructure/OAuth/InternalClientCredentials.php | head -120
echo "== usages =="; grep -rn "InternalClientCredentials\|FARMACLOUD_PASSWORD\|FARMACLOUD_USER" /tmp/ab/web/src /tmp/ab/web/config 2>/dev/null | head -20
echo "== ClientResourcePolicy.php =="; cat /tmp/ab/web/src/Api/Domain/Service/ClientResourcePolicy.php | head -120
echo "== resource provider impl =="; grep -rn "ClientResourceProvider" /tmp/ab/web/src | head -10
