\echo '=== BASIC 1: open jobs, best paid first'
SELECT title, company, salary_max FROM open_jobs ORDER BY salary_max DESC;
\echo '=== BASIC 2: seekers from Bishkek with 1+ years of experience'
SELECT u.full_name, s.experience_years FROM job_seekers s
JOIN users u ON u.user_id = s.seeker_id
WHERE s.city = 'Bishkek' AND s.experience_years >= 1 ORDER BY 2 DESC;
\echo '=== JOIN: who applied where (first 10)'
SELECT u.full_name, j.title, c.name AS company, a.status
FROM applications a
JOIN users u ON u.user_id = a.seeker_id
JOIN jobs j USING (job_id)
JOIN companies c USING (company_id)
ORDER BY a.application_id
LIMIT 10;
\echo '=== GROUP BY + HAVING: jobs with 2 or more applications'
SELECT j.title, COUNT(*) AS applications FROM applications a
JOIN jobs j USING (job_id) GROUP BY j.job_id, j.title HAVING COUNT(*) >= 2;
\echo '=== LEFT JOIN: jobs with no applications'
SELECT j.title FROM jobs j LEFT JOIN applications a USING (job_id)
WHERE a.application_id IS NULL;
\echo '=== CORRELATED SUBQUERY: jobs paid above their company average'
SELECT j.title, j.salary_max FROM jobs j WHERE j.salary_max >
 (SELECT AVG(salary_max) FROM jobs x WHERE x.company_id = j.company_id);
\echo '=== CTE: best skill matches between candidates and jobs (top 15)'
WITH required AS (
  SELECT job_id, COUNT(*) AS total FROM job_skills GROUP BY job_id
), matched AS (
  SELECT js.job_id, ss.seeker_id, COUNT(*) AS have
  FROM job_skills js JOIN seeker_skills ss USING (skill_id)
  GROUP BY js.job_id, ss.seeker_id
)
SELECT j.title, u.full_name, ROUND(100.0 * m.have / r.total) AS match_percent
FROM matched m
JOIN required r USING (job_id)
JOIN jobs j USING (job_id)
JOIN users u ON u.user_id = m.seeker_id
WHERE j.status = 'open' AND 100.0 * m.have / r.total >= 60
ORDER BY match_percent DESC, j.title, u.full_name
LIMIT 15;
\echo '=== WINDOW FUNCTION: salary rank inside each company'
SELECT c.name, j.title, j.salary_max,
  RANK() OVER (PARTITION BY c.company_id ORDER BY j.salary_max DESC) AS salary_rank
FROM jobs j JOIN companies c USING (company_id);
\echo '=== STATUS HISTORY, filled by trigger (first 10)'
SELECT application_id, old_status, new_status FROM application_history ORDER BY history_id
LIMIT 10;
