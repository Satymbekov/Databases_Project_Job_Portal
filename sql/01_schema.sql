-- Job Portal and Recruitment Management System: schema
DROP TABLE IF EXISTS application_history, interviews, applications, job_skills, jobs,
  seeker_skills, skills, job_seekers, companies, users CASCADE;

CREATE TABLE users (
  user_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email      VARCHAR(100) NOT NULL UNIQUE,
  full_name  VARCHAR(100) NOT NULL,
  role       VARCHAR(10)  NOT NULL CHECK (role IN ('seeker','recruiter','admin')),
  created_at TIMESTAMP    NOT NULL DEFAULT now()
);
CREATE TABLE companies (
  company_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name         VARCHAR(100) NOT NULL UNIQUE,
  city         VARCHAR(60)  NOT NULL,
  recruiter_id INT NOT NULL REFERENCES users(user_id)
);
CREATE TABLE job_seekers (
  seeker_id        INT PRIMARY KEY REFERENCES users(user_id) ON DELETE CASCADE,
  city             VARCHAR(60) NOT NULL,
  experience_years INT NOT NULL DEFAULT 0 CHECK (experience_years >= 0)
);
CREATE TABLE skills (
  skill_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name     VARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE seeker_skills (
  seeker_id INT REFERENCES job_seekers(seeker_id) ON DELETE CASCADE,
  skill_id  INT REFERENCES skills(skill_id),
  PRIMARY KEY (seeker_id, skill_id)
);
CREATE TABLE jobs (
  job_id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id INT NOT NULL REFERENCES companies(company_id) ON DELETE CASCADE,
  title      VARCHAR(100) NOT NULL,
  salary_min INT NOT NULL CHECK (salary_min > 0),
  salary_max INT NOT NULL,
  status     VARCHAR(10) NOT NULL DEFAULT 'open' CHECK (status IN ('open','closed')),
  deadline   DATE NOT NULL,
  CHECK (salary_max >= salary_min)
);
CREATE TABLE job_skills (
  job_id   INT REFERENCES jobs(job_id) ON DELETE CASCADE,
  skill_id INT REFERENCES skills(skill_id),
  PRIMARY KEY (job_id, skill_id)
);
CREATE TABLE applications (
  application_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  job_id     INT NOT NULL REFERENCES jobs(job_id) ON DELETE CASCADE,
  seeker_id  INT NOT NULL REFERENCES job_seekers(seeker_id) ON DELETE CASCADE,
  status     VARCHAR(12) NOT NULL DEFAULT 'submitted'
             CHECK (status IN ('submitted','interview','accepted','rejected')),
  applied_at TIMESTAMP NOT NULL DEFAULT now(),
  UNIQUE (job_id, seeker_id)
);
CREATE TABLE interviews (
  interview_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  application_id INT NOT NULL REFERENCES applications(application_id) ON DELETE CASCADE,
  scheduled_at   TIMESTAMP NOT NULL,
  result         VARCHAR(10) NOT NULL DEFAULT 'pending' CHECK (result IN ('pending','passed','failed'))
);
CREATE TABLE application_history (
  history_id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  application_id INT NOT NULL REFERENCES applications(application_id) ON DELETE CASCADE,
  old_status     VARCHAR(12),
  new_status     VARCHAR(12) NOT NULL,
  changed_at     TIMESTAMP NOT NULL DEFAULT now()
);
