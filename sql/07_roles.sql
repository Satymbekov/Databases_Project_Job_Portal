-- Security roles: job seeker, recruiter, reporting.
-- Roles belong to the whole PostgreSQL server, so create them only if missing.
\set QUIET on
DO $$
DECLARE r TEXT;
BEGIN
  FOREACH r IN ARRAY ARRAY['jp_seeker','jp_recruiter','jp_reporter'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', r);
    END IF;
  END LOOP;
END $$;

-- The history trigger must be able to write even when a seeker applies
ALTER FUNCTION log_status() SECURITY DEFINER SET search_path = public, pg_temp;

-- Which portal user is connected. A real application sets this after login.
CREATE OR REPLACE FUNCTION current_app_user() RETURNS INT AS $$
  SELECT NULLIF(current_setting('app.user_id', true), '')::INT;
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION my_job_ids() RETURNS SETOF INT AS $$
  SELECT j.job_id FROM jobs j JOIN companies c USING (company_id)
  WHERE c.recruiter_id = current_app_user();
$$ LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, pg_temp;

-- Reporting views: only totals, no personal data
CREATE OR REPLACE VIEW report_company_stats AS
SELECT c.name AS company,
       COUNT(DISTINCT j.job_id) AS jobs,
       COUNT(a.application_id)  AS applications
FROM companies c
LEFT JOIN jobs j USING (company_id)
LEFT JOIN applications a USING (job_id)
GROUP BY c.company_id, c.name;

CREATE OR REPLACE VIEW report_application_status AS
SELECT status, COUNT(*) AS applications FROM applications GROUP BY status;

-- Table rights (what a role may do)
GRANT USAGE ON SCHEMA public TO jp_seeker, jp_recruiter, jp_reporter;

GRANT SELECT ON open_jobs, jobs, companies, skills, job_skills TO jp_seeker;
GRANT SELECT, INSERT ON applications TO jp_seeker;
GRANT SELECT, INSERT, DELETE ON seeker_skills TO jp_seeker;
GRANT SELECT ON interviews TO jp_seeker;

GRANT SELECT ON companies, skills, job_skills, job_seekers, seeker_skills TO jp_recruiter;
GRANT SELECT (user_id, full_name, email) ON users TO jp_recruiter;
GRANT SELECT, INSERT, UPDATE ON jobs, interviews TO jp_recruiter;
GRANT SELECT ON applications, application_history TO jp_recruiter;
GRANT UPDATE (status) ON applications TO jp_recruiter;

GRANT SELECT ON report_company_stats, report_application_status TO jp_reporter;

-- Row-level security (which rows a role may see)
ALTER TABLE applications  ENABLE ROW LEVEL SECURITY;
ALTER TABLE seeker_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE interviews    ENABLE ROW LEVEL SECURITY;
ALTER TABLE jobs          ENABLE ROW LEVEL SECURITY;
ALTER TABLE application_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY seeker_own_apps ON applications TO jp_seeker
  USING (seeker_id = current_app_user())
  WITH CHECK (seeker_id = current_app_user() AND status = 'submitted');
CREATE POLICY recruiter_apps ON applications TO jp_recruiter
  USING (job_id IN (SELECT my_job_ids()));

CREATE POLICY seeker_own_skills ON seeker_skills TO jp_seeker
  USING (seeker_id = current_app_user());
CREATE POLICY recruiter_read_skills ON seeker_skills FOR SELECT TO jp_recruiter
  USING (true);

CREATE POLICY seeker_own_interviews ON interviews FOR SELECT TO jp_seeker
  USING (application_id IN (SELECT application_id FROM applications));
CREATE POLICY recruiter_interviews ON interviews TO jp_recruiter
  USING (application_id IN (SELECT application_id FROM applications));

CREATE POLICY everyone_read_jobs ON jobs FOR SELECT TO jp_seeker, jp_recruiter
  USING (true);
CREATE POLICY recruiter_add_jobs ON jobs FOR INSERT TO jp_recruiter
  WITH CHECK (company_id IN (SELECT company_id FROM companies WHERE recruiter_id = current_app_user()));
CREATE POLICY recruiter_edit_jobs ON jobs FOR UPDATE TO jp_recruiter
  USING (company_id IN (SELECT company_id FROM companies WHERE recruiter_id = current_app_user()));

CREATE POLICY recruiter_history ON application_history FOR SELECT TO jp_recruiter
  USING (application_id IN (SELECT application_id FROM applications));
\set QUIET off

\echo '=== ROLE 1: seeker Aliya (user 5) sees only her own applications'
SET ROLE jp_seeker;
SET app.user_id = '5';
SELECT application_id, job_id, seeker_id, status FROM applications ORDER BY 1;
\echo '--- Expected ERROR: a seeker cannot read the users table'
SELECT * FROM users;
\echo '--- Expected ERROR: a seeker cannot apply in another person''s name'
INSERT INTO applications (job_id, seeker_id) VALUES (2, 4);

\echo '=== ROLE 2: recruiter of DataSoft (user 2) sees only applications to own jobs'
SET ROLE jp_recruiter;
SET app.user_id = '2';
SELECT c.name AS company, COUNT(*) AS visible_applications
FROM applications a JOIN jobs j USING (job_id) JOIN companies c USING (company_id)
GROUP BY c.name;
\echo '--- UPDATE of a TechNova job changes 0 rows'
UPDATE jobs SET title = 'Hacked' WHERE job_id = 2;
\echo '--- Expected ERROR: a recruiter cannot delete jobs'
DELETE FROM jobs WHERE job_id = 3;

\echo '=== ROLE 3: reporting role sees only totals'
SET ROLE jp_reporter;
SELECT * FROM report_company_stats ORDER BY company;
SELECT * FROM report_application_status ORDER BY status;
\echo '--- Expected ERROR: no access to personal data'
SELECT * FROM applications;

RESET ROLE;
RESET app.user_id;
