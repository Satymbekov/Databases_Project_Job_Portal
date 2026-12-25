-- Import more test data from CSV files.
-- CSV goes into temporary "staging" tables first, then into the normalized tables.
CREATE TEMP TABLE stg_seekers (email TEXT, full_name TEXT, city TEXT, experience_years INT, skills TEXT);
CREATE TEMP TABLE stg_jobs (company TEXT, title TEXT, salary_min INT, salary_max INT, days_open INT, skills TEXT);
CREATE TEMP TABLE stg_apps (n SERIAL, email TEXT, job_title TEXT);

\copy stg_seekers FROM 'data/job_seekers.csv' WITH (FORMAT csv, HEADER true)
\copy stg_jobs FROM 'data/jobs.csv' WITH (FORMAT csv, HEADER true)
\copy stg_apps (email, job_title) FROM 'data/applications.csv' WITH (FORMAT csv, HEADER true)

BEGIN;
INSERT INTO skills (name)
SELECT DISTINCT unnest(string_to_array(skills, ';')) FROM stg_seekers
ON CONFLICT (name) DO NOTHING;

INSERT INTO users (email, full_name, role)
SELECT email, full_name, 'seeker' FROM stg_seekers;

INSERT INTO job_seekers (seeker_id, city, experience_years)
SELECT u.user_id, s.city, s.experience_years
FROM stg_seekers s JOIN users u USING (email);

-- "SQL;Git" in one CSV cell becomes separate rows (1NF)
INSERT INTO seeker_skills (seeker_id, skill_id)
SELECT u.user_id, k.skill_id
FROM stg_seekers s
JOIN users u USING (email)
CROSS JOIN LATERAL unnest(string_to_array(s.skills, ';')) AS x(skill)
JOIN skills k ON k.name = x.skill;

INSERT INTO jobs (company_id, title, salary_min, salary_max, deadline)
SELECT c.company_id, s.title, s.salary_min, s.salary_max, CURRENT_DATE + s.days_open
FROM stg_jobs s JOIN companies c ON c.name = s.company;

INSERT INTO job_skills (job_id, skill_id)
SELECT j.job_id, k.skill_id
FROM stg_jobs s
JOIN jobs j ON j.title = s.title
CROSS JOIN LATERAL unnest(string_to_array(s.skills, ';')) AS x(skill)
JOIN skills k ON k.name = x.skill;

INSERT INTO applications (job_id, seeker_id)
SELECT j.job_id, u.user_id
FROM stg_apps a
JOIN users u USING (email)
JOIN jobs j ON j.title = a.job_title
ORDER BY a.n;
COMMIT;

DROP TABLE stg_seekers, stg_jobs, stg_apps;
