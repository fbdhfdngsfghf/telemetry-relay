#!/bin/bash
export PGCONNECT_TIMEOUT=4
q() { PGPASSWORD="$1" timeout 12 psql -h "$2" -U postgres -d "$3" -Atc "$4" 2>&1; }
echo "=== .19 core: tables (top by size) ==="
q qSRhEWLc53zh 10.146.128.19 core "select schemaname||'.'||relname||' '||pg_size_pretty(pg_total_relation_size(relid))||' rows='||n_live_tup from pg_stat_user_tables order by pg_total_relation_size(relid) desc limit 40;"
echo "=== .19 core: user-ish tables ==="
q qSRhEWLc53zh 10.146.128.19 core "select table_schema||'.'||table_name from information_schema.tables where table_schema not in ('pg_catalog','information_schema') and (table_name ilike '%user%' or table_name ilike '%account%' or table_name ilike '%customer%' or table_name ilike '%session%' or table_name ilike '%token%' or table_name ilike '%admin%' or table_name ilike '%oauth%' or table_name ilike '%login%') order by 1;"
echo "=== .2 billing: tables ==="
q 4jtEZ1LtH2rs 10.146.128.2 billing "select table_schema||'.'||table_name from information_schema.tables where table_schema not in ('pg_catalog','information_schema') order by 1 limit 60;"
echo "=== .2 oauth: tables top ==="
q 4jtEZ1LtH2rs 10.146.128.2 oauth "select schemaname||'.'||relname||' '||pg_size_pretty(pg_total_relation_size(relid))||' rows='||n_live_tup from pg_stat_user_tables order by pg_total_relation_size(relid) desc limit 25;"
echo "=== .6 profile-api: tables ==="
q 107Zqoo9lyVK 10.146.128.6 profile-api "select schemaname||'.'||relname||' '||pg_size_pretty(pg_total_relation_size(relid))||' rows='||n_live_tup from pg_stat_user_tables order by pg_total_relation_size(relid) desc limit 25;"
echo "=== .6 marketplace-api: tables ==="
q 107Zqoo9lyVK 10.146.128.6 marketplace-api "select schemaname||'.'||relname||' '||pg_size_pretty(pg_total_relation_size(relid))||' rows='||n_live_tup from pg_stat_user_tables order by pg_total_relation_size(relid) desc limit 25;"
