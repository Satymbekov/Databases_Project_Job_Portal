# Data dictionary

PK = primary key, FK = foreign key, UQ = unique.

## users
Every account in the portal.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| user_id | integer | PK | yes | Account number |
| email | varchar(100) | UQ | yes | Login email, no duplicates |
| full_name | varchar(100) |  | yes | Name of the person |
| role | varchar(10) |  | yes | seeker, recruiter or admin |
| created_at | timestamp |  | yes | When the account was created |

## companies
Employers.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| company_id | integer | PK | yes | Company number |
| name | varchar(100) | UQ | yes | Company name, no duplicates |
| city | varchar(60) |  | yes | City of the company |
| recruiter_id | integer | FK | yes | User who manages the company |

## job_seekers
Profile of a job seeker (one-to-one with users).

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| seeker_id | integer | PK, FK | yes | The same number as users.user_id |
| city | varchar(60) |  | yes | City of the seeker |
| experience_years | integer |  | yes | Years of experience, 0 or more |

## skills
List of skills.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| skill_id | integer | PK | yes | Skill number |
| name | varchar(50) | UQ | yes | Skill name, no duplicates |

## seeker_skills
Which seeker has which skill (many-to-many).

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| seeker_id | integer | PK, FK | yes | Seeker |
| skill_id | integer | PK, FK | yes | Skill |

## jobs
Vacancies.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| job_id | integer | PK | yes | Vacancy number |
| company_id | integer | FK | yes | Company that posted it |
| title | varchar(100) |  | yes | Job title |
| salary_min | integer |  | yes | Lowest salary, more than 0 |
| salary_max | integer |  | yes | Highest salary, not below salary_min |
| status | varchar(10) |  | yes | open or closed |
| deadline | date |  | yes | Last day to apply |

## job_skills
Which skills a job requires (many-to-many).

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| job_id | integer | PK, FK | yes | Vacancy |
| skill_id | integer | PK, FK | yes | Required skill |

## applications
Applications; one seeker applies to one job only once.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| application_id | integer | PK | yes | Application number |
| job_id | integer | FK, UQ | yes | Vacancy |
| seeker_id | integer | FK, UQ | yes | Who applied |
| status | varchar(12) |  | yes | submitted, interview, accepted or rejected |
| applied_at | timestamp |  | yes | When it was sent |

## interviews
Interviews for applications.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| interview_id | integer | PK | yes | Interview number |
| application_id | integer | FK | yes | Application |
| scheduled_at | timestamp |  | yes | Date and time |
| result | varchar(10) |  | yes | pending, passed or failed |

## application_history
Status changes, filled by a trigger.

| Column | Type | Key | Required | Meaning |
| --- | --- | --- | --- | --- |
| history_id | integer | PK | yes | Record number |
| application_id | integer | FK | yes | Application |
| old_status | varchar(12) |  | no | Previous status (empty for a new one) |
| new_status | varchar(12) |  | yes | New status |
| changed_at | timestamp |  | yes | When it changed |

## Views

| View | Meaning |
| --- | --- |
| open_jobs | Vacancies that are open and not expired |
| report_company_stats | Number of jobs and applications per company |
| report_application_status | Number of applications per status |
