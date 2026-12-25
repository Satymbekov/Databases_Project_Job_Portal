#!/bin/bash
# Rebuilds the database from zero and runs every demonstration
set -e
export PAGER=cat PSQL_PAGER=cat   # print long results without paging
cd "$(dirname "$0")"
dropdb --if-exists job_portal
createdb job_portal
for f in sql/01_schema.sql sql/02_logic.sql sql/03_data.sql sql/03b_import_csv.sql; do
  psql -q -v ON_ERROR_STOP=1 -d job_portal -f "$f" > /dev/null
done
psql -d job_portal -f sql/04_queries.sql
psql -d job_portal -f sql/05_transactions.sql
psql -d job_portal -f sql/06_indexes.sql
psql -d job_portal -f sql/07_roles.sql
psql -d job_portal -f sql/08_sql_injection.sql
bash scripts/isolation.sh
echo "DONE"
