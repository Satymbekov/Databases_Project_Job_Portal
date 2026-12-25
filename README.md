# Job Portal and Recruitment Management System

Final project, Databases course, American University of Central Asia (AUCA). PostgreSQL.

## Team
- Bekzat Satymbekov

## About
A database for a job portal. Job seekers keep their skills and apply for vacancies,
recruiters publish vacancies, review applications and schedule interviews, and
reports show totals.

The database itself enforces the main rules:
- one email means one account;
- a seeker can apply to the same job only once;
- applications to closed or expired jobs are refused;
- the highest salary cannot be below the lowest;
- every status change of an application is written to the history;
- each role sees only the data it needs.

## ER diagram
![ER diagram](docs/er_diagram.png)

## Tables
| Table | Stores |
| --- | --- |
| users | accounts: seekers, recruiters, admin |
| companies | employers and their recruiter |
| job_seekers | seeker profiles |
| skills | list of skills |
| seeker_skills | skills of each seeker |
| jobs | vacancies |
| job_skills | skills required by each vacancy |
| applications | who applied to which job, and the status |
| interviews | interview dates and results |
| application_history | status changes |

All columns are described in the [data dictionary](docs/data_dictionary.md).
The tables are in third normal form, see [design](docs/design.md).

## Features
| Topic | What is shown | File |
| --- | --- | --- |
| Schema | keys, UNIQUE, CHECK, cascading deletes | sql/01_schema.sql |
| Logic | 2 triggers, a function, a view | sql/02_logic.sql |
| Data | hand-written sample data | sql/03_data.sql |
| CSV import | staging tables and `\copy` | sql/03b_import_csv.sql, data/ |
| Queries | filtering, JOIN, GROUP BY, HAVING, subquery, CTE, window function | sql/04_queries.sql |
| Transactions | COMMIT, ROLLBACK, SAVEPOINT | sql/05_transactions.sql |
| Isolation levels | READ COMMITTED, REPEATABLE READ, SERIALIZABLE | scripts/isolation.sh |
| Indexes | Seq Scan against Index Scan | sql/06_indexes.sql |
| Security roles | GRANT and row-level security | sql/07_roles.sql |
| SQL injection | unsafe and safe queries | sql/08_sql_injection.sql |
| Backup | pg_dump and pg_restore | backup/ |

## How to run
Requirements: PostgreSQL 16 or newer, a running server, and a user that may create
databases and roles (the default Homebrew user can). Commands are run from the project folder.

```bash
bash run.sh
```

The script **deletes and recreates** the `job_portal` database, loads the data and runs
all demonstrations in this order: 01, 02, 03, 03b, 04, 05, 06, 07, 08, isolation.
It ends with `DONE`.

Several `ERROR` messages are expected. They show that the protection works:

| Error | Meaning |
| --- | --- |
| Job 4 is closed or expired | the trigger refused an application |
| permission denied for table users / jobs / applications | the role has no right |
| new row violates row-level security policy | a seeker tried to apply for another person |
| could not serialize access due to concurrent update | two transactions changed one row |

To run only the isolation demonstration again: `bash scripts/isolation.sh`

## Index results
| | Without index | With index |
| --- | --- | --- |
| Plan | Seq Scan | Index Scan |
| Time, 200,000 rows | 8.187 ms | 0.025 ms |

Details: [index results](docs/index_results.md).

## Security
Three roles: `jp_seeker`, `jp_recruiter`, `jp_reporter`. Details and limits: [security](docs/security.md).

## Backup and restore
```bash
bash backup/backup.sh    # writes backup/job_portal.dump
bash backup/restore.sh   # restores into job_portal_restored
```
The original database is not touched by the restore. The dump file is not stored in Git.

## Structure
```
job-portal/
├── sql/          schema, logic, data, queries, demonstrations
├── data/         CSV files with test data
├── scripts/      isolation level demonstration
├── backup/       backup and restore
├── docs/         ER diagram, data dictionary, design, security, index results
├── screenshots/  results
└── run.sh        builds everything
```

## Limitations
This is a database project: there is no web interface. All data is invented for testing.
