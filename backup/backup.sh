#!/bin/bash
set -e
cd "$(dirname "$0")"
pg_dump -Fc -d job_portal -f job_portal.dump
echo "Backup saved: backup/job_portal.dump"
