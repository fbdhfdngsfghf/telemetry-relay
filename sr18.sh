#!/bin/bash
export PGCONNECT_TIMEOUT=4
q() { PGPASSWORD="$1" timeout 12 psql -h "$2" -U postgres -d "$3" -Atc "$4" 2>&1; }
echo "=== oauth.client cols ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select column_name||':'||data_type from information_schema.columns where table_name='client' order by ordinal_position;"
echo "=== oauth.client rows ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select * from client limit 12;" | cut -c1-1500
echo "=== oauth.organizations_clients cols ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select column_name||':'||data_type from information_schema.columns where table_name='organizations_clients' order by ordinal_position;"
echo "=== oauth.organizations_clients sample ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select * from organizations_clients limit 3;" | cut -c1-1200
echo "=== oauth.session cols ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select column_name||':'||data_type from information_schema.columns where table_name='session' order by ordinal_position;"
echo "=== oauth.access_token cols ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select column_name||':'||data_type from information_schema.columns where table_name='access_token' order by ordinal_position;"
echo "=== oauth.access_token last 2 ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select * from access_token order by id desc limit 2;" | cut -c1-1200
echo "=== core.users cols ==="
q qSRhEWLc53zh 10.146.128.19 core "select column_name||':'||data_type from information_schema.columns where table_name='users' order by ordinal_position;"
echo "=== core.users sample ==="
q qSRhEWLc53zh 10.146.128.19 core "select * from users limit 2;" | cut -c1-1500
echo "=== core.user_roles ==="
q qSRhEWLc53zh 10.146.128.19 core "select * from user_roles limit 15;" | cut -c1-500
echo "=== core.organizations cols ==="
q qSRhEWLc53zh 10.146.128.19 core "select column_name||':'||data_type from information_schema.columns where table_name='organizations' order by ordinal_position;" | tr '\n' ' '
