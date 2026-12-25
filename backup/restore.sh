#!/bin/bash
# Restores into a NEW database, the original stays untouched
set -e
cd "$(dirname "$0")"
dropdb --if-exists job_portal_restored
createdb job_portal_restored
pg_restore -d job_portal_restored job_portal.dump
psql -d job_portal_restored -c "SELECT COUNT(*) AS applications FROM applications;"
