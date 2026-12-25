# ER diagram

![ER diagram](er_diagram.png)

The same diagram in Mermaid:

```mermaid
erDiagram
  users ||--o| job_seekers : is
  users ||--o{ companies : manages
  companies ||--o{ jobs : posts
  job_seekers ||--o{ applications : sends
  jobs ||--o{ applications : receives
  applications ||--o{ interviews : has
  applications ||--o{ application_history : logs
  job_seekers ||--o{ seeker_skills : has
  skills ||--o{ seeker_skills : in
  jobs ||--o{ job_skills : requires
  skills ||--o{ job_skills : in
  users {
    integer user_id PK
    varchar email UK
    varchar full_name
    varchar role
    timestamp created_at
  }
  companies {
    integer company_id PK
    varchar name UK
    varchar city
    integer recruiter_id FK
  }
  job_seekers {
    integer seeker_id PK, FK
    varchar city
    integer experience_years
  }
  skills {
    integer skill_id PK
    varchar name UK
  }
  seeker_skills {
    integer seeker_id PK, FK
    integer skill_id PK, FK
  }
  jobs {
    integer job_id PK
    integer company_id FK
    varchar title
    integer salary_min
    integer salary_max
    varchar status
    date deadline
  }
  job_skills {
    integer job_id PK, FK
    integer skill_id PK, FK
  }
  applications {
    integer application_id PK
    integer job_id FK, UK
    integer seeker_id FK, UK
    varchar status
    timestamp applied_at
  }
  interviews {
    integer interview_id PK
    integer application_id FK
    timestamp scheduled_at
    varchar result
  }
  application_history {
    integer history_id PK
    integer application_id FK
    varchar old_status
    varchar new_status
    timestamp changed_at
  }
```
