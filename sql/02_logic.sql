-- Triggers, function and view

-- Refuse applications to closed or expired jobs
CREATE OR REPLACE FUNCTION check_job_open() RETURNS trigger AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM jobs WHERE job_id = NEW.job_id
                 AND status = 'open' AND deadline >= CURRENT_DATE) THEN
    RAISE EXCEPTION 'Job % is closed or expired', NEW.job_id;
  END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_check_job BEFORE INSERT ON applications
  FOR EACH ROW EXECUTE FUNCTION check_job_open();

-- Keep a history of application statuses
CREATE OR REPLACE FUNCTION log_status() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO application_history (application_id, new_status)
    VALUES (NEW.application_id, NEW.status);
  ELSIF NEW.status <> OLD.status THEN
    INSERT INTO application_history (application_id, old_status, new_status)
    VALUES (NEW.application_id, OLD.status, NEW.status);
  END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_log_status AFTER INSERT OR UPDATE ON applications
  FOR EACH ROW EXECUTE FUNCTION log_status();

CREATE OR REPLACE FUNCTION apply_for_job(p_seeker INT, p_job INT) RETURNS INT AS $$
  INSERT INTO applications (seeker_id, job_id) VALUES (p_seeker, p_job)
  RETURNING application_id;
$$ LANGUAGE sql;

CREATE OR REPLACE VIEW open_jobs AS
SELECT j.job_id, j.title, c.name AS company, c.city, j.salary_min, j.salary_max, j.deadline
FROM jobs j JOIN companies c USING (company_id)
WHERE j.status = 'open' AND j.deadline >= CURRENT_DATE;
