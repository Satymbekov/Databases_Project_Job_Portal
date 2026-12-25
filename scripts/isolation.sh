#!/bin/bash
# Isolation levels: two sessions (A and B) work with the same row at the same time.
# Session A reads, waits 3 seconds, reads again. Session B changes the row in between.
DB=job_portal
Q="SELECT salary_max FROM jobs WHERE job_id = 3"
ORIGINAL=$(psql -d $DB -Atc "$Q")

reset_salary() {
  psql -q -d $DB -c "UPDATE jobs SET salary_max = $ORIGINAL WHERE job_id = 3"
}

read_twice() {   # $1 = isolation level
  echo
  echo "=== $1: session A reads, B commits +1000, A reads again"
  ( sleep 1; psql -q -d $DB -c "UPDATE jobs SET salary_max = salary_max + 1000 WHERE job_id = 3" ) &
  psql -d $DB <<SQL
BEGIN ISOLATION LEVEL $1;
$Q;
SELECT pg_sleep(3);
$Q;
COMMIT;
SQL
  wait
  reset_salary
}

read_twice "READ COMMITTED"    # second read shows the new value
read_twice "REPEATABLE READ"   # second read shows the old value

echo
echo "=== SERIALIZABLE: A and B update the same row, A must get an ERROR"
( sleep 1; psql -q -d $DB -c "BEGIN ISOLATION LEVEL SERIALIZABLE; UPDATE jobs SET salary_max = salary_max + 1000 WHERE job_id = 3; COMMIT;" ) &
psql -d $DB <<SQL
BEGIN ISOLATION LEVEL SERIALIZABLE;
$Q;
SELECT pg_sleep(3);
UPDATE jobs SET salary_max = salary_max + 2000 WHERE job_id = 3;
ROLLBACK;
SQL
wait
reset_salary
echo
echo "Original salary restored: $(psql -d $DB -Atc "$Q")"
