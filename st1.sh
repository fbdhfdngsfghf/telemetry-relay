#!/bin/bash
echo "WHOAMI: $(id) HOST: $(hostname)"
which psql nc curl python3 2>&1
echo "--- pg check ---"
PGPASSWORD=mip5Nm8P7UVCpEmh timeout 8 psql -h 10.17.0.75 -p 5432 -U lago -d lago -At -c "select current_user, version(); select usesuper from pg_user where usename=current_user;" 2>&1 | head -5
