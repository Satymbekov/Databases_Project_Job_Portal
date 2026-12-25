# Index: before and after

Test: find one email among 200,000 rows (`sql/06_indexes.sql`), measured with `EXPLAIN ANALYZE` on a Mac.

| | Without index | With index |
| --- | --- | --- |
| Plan | Seq Scan | Index Scan |
| How it searches | reads every row | goes through a B-tree to the row |
| Execution time | 8.187 ms | 0.025 ms |

The indexed search was about 300 times faster. Times differ a little on every run.

## Indexes kept in the project
| Index | Column | Helps to |
| --- | --- | --- |
| idx_app_seeker | applications(seeker_id) | find the applications of one seeker |
| idx_jobs_company | jobs(company_id) | find the vacancies of one company |
| idx_jobs_open | jobs(deadline), only open jobs | find open vacancies by deadline |

The tables of the project are small, so PostgreSQL may still read them fully.
That is why the measurement uses a separate large table.
