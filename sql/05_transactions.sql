\echo '=== 1. COMMIT: accept a candidate and close the job together'
BEGIN;
  UPDATE interviews   SET result = 'passed'   WHERE application_id = 1;
  UPDATE applications SET status = 'accepted' WHERE application_id = 1;
  UPDATE applications SET status = 'rejected' WHERE job_id = 1 AND application_id <> 1;
  UPDATE jobs         SET status = 'closed'   WHERE job_id = 1;
COMMIT;
SELECT application_id, job_id, status FROM applications WHERE job_id = 1 ORDER BY 1;

\echo '=== 2. ROLLBACK: cancel a change'
BEGIN;
  DELETE FROM applications WHERE job_id = 2;
ROLLBACK;
SELECT COUNT(*) AS still_there FROM applications WHERE job_id = 2;

\echo '=== 3. SAVEPOINT: undo only one step'
BEGIN;
  UPDATE jobs SET salary_max = salary_max + 5000 WHERE job_id = 3;
  SAVEPOINT before_close;
  UPDATE jobs SET status = 'closed' WHERE job_id = 3;
  ROLLBACK TO SAVEPOINT before_close;
COMMIT;
SELECT title, salary_max, status FROM jobs WHERE job_id = 3;

\echo '=== 4. Expected ERROR: applying to a closed job'
SELECT apply_for_job(5, 4);
