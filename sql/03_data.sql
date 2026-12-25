-- Sample data
INSERT INTO users (email, full_name, role) VALUES
 ('hr@technova.kg','Aida Sultanova','recruiter'),   -- 1
 ('hr@datasoft.kg','Timur Asanov','recruiter'),     -- 2
 ('hr@finline.kg','Nurai Bekova','recruiter'),      -- 3
 ('azamat@mail.kg','Azamat Toktogulov','seeker'),   -- 4
 ('aliya@mail.kg','Aliya Zhumabaeva','seeker'),     -- 5
 ('daniel@mail.kg','Daniel Kim','seeker'),          -- 6
 ('meerim@mail.kg','Meerim Osmonova','seeker'),     -- 7
 ('admin@portal.kg','Portal Admin','admin');        -- 8

INSERT INTO companies (name, city, recruiter_id) VALUES
 ('TechNova','Bishkek',1), ('DataSoft','Bishkek',2), ('FinLine','Osh',3);
INSERT INTO job_seekers VALUES (4,'Bishkek',1), (5,'Bishkek',3), (6,'Osh',0), (7,'Bishkek',5);
INSERT INTO skills (name) VALUES ('C#'),('SQL'),('PostgreSQL'),('Git'),('Python'),('JavaScript');
INSERT INTO seeker_skills VALUES (4,1),(4,2),(4,4),(5,2),(5,3),(5,5),(6,6),(6,4),(7,1),(7,2),(7,3),(7,4);

INSERT INTO jobs (company_id, title, salary_min, salary_max, status, deadline) VALUES
 (1,'Junior .NET Developer',40000,60000,'open',  CURRENT_DATE + 60),
 (1,'Backend Developer',    80000,120000,'open', CURRENT_DATE + 45),
 (2,'Data Analyst',         50000,80000,'open',  CURRENT_DATE + 30),
 (2,'Database Administrator',90000,130000,'closed', CURRENT_DATE - 10),
 (3,'Frontend Intern',      20000,30000,'open',  CURRENT_DATE + 90);
INSERT INTO job_skills VALUES (1,1),(1,2),(1,4),(2,1),(2,3),(2,4),(3,2),(3,5),(4,3),(4,2),(5,6),(5,4);

SELECT apply_for_job(4,1);
SELECT apply_for_job(5,3);
SELECT apply_for_job(7,1);
SELECT apply_for_job(7,2);
SELECT apply_for_job(6,5);

UPDATE applications SET status = 'interview' WHERE application_id IN (1,4);
INSERT INTO interviews (application_id, scheduled_at) VALUES
 (1, CURRENT_DATE + INTERVAL '3 days 10 hours'),
 (4, CURRENT_DATE + INTERVAL '5 days 15 hours');
