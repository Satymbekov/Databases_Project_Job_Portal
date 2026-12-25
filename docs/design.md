# Design

## Tables
- users: every account (seeker, recruiter, admin)
- companies: employers and their recruiter
- job_seekers: profile of a seeker (one-to-one with users)
- skills, seeker_skills, job_skills: skills and two many-to-many links
- jobs: vacancies
- applications: a seeker applies to a job once
- interviews: interviews for an application
- application_history: status changes, filled by a trigger

## Normalization
- 1NF: one value per cell; skills are rows, not a comma-separated list.
- 2NF: link tables have only their composite key, so nothing depends on part of it.
- 3NF: company city is stored in companies, not repeated in jobs.

## Isolation levels (scripts/isolation.sh)
Two sessions work with the same salary at the same time.

| Level | What session A sees after B commits |
| --- | --- |
| READ COMMITTED (default) | the new value |
| REPEATABLE READ | the old value, from its own snapshot |
| SERIALIZABLE | an error if A then updates the same row; the transaction must be repeated |

REPEATABLE READ gives the same update error. SERIALIZABLE additionally detects conflicts
between transactions that change different rows.

## Backup and recovery
- `backup/backup.sh` makes a full dump with pg_dump (custom format).
- `backup/restore.sh` restores it into job_portal_restored and checks the data.
- Plan: daily full backup, keep the last 7 copies, store one copy off the computer, test restore weekly.
- Roles belong to the server, not to one database: on a new server run sql/07_roles.sql or use `pg_dumpall --roles-only`.
