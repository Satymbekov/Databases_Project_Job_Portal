# Security

## Roles
| Role | Can | Cannot |
| --- | --- | --- |
| jp_seeker | see jobs, see and send own applications, manage own skills, see own interviews | read users, see other people's applications, change a status |
| jp_recruiter | see applications to own company, add and edit own jobs, manage interviews, change statuses | change other companies' jobs, delete jobs |
| jp_reporter | read two report views with totals | read any table with personal data |

Two levels of protection:
- GRANT decides which tables and columns a role can use.
- Row-level security decides which rows the role can see.

The database learns who is connected from the `app.user_id` setting. In a real system the
application server sets it after login. A person with direct SQL access could change it,
so direct database accounts must not be given to portal users.

## SQL injection (`sql/08_sql_injection.sql`)
The attack sends `x' OR '1'='1` instead of an email.

- Unsafe function: the input is glued into the query text, the condition becomes always true, all users leak.
- Safe function (`EXECUTE ... USING`) and prepared statement: the input stays a value, 0 rows.
