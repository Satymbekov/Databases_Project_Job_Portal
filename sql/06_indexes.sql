-- Demonstration on a separate large table, so project data stays clean
DROP TABLE IF EXISTS index_demo;
CREATE TABLE index_demo AS
SELECT g AS id, 'user' || g || '@mail.kg' AS email FROM generate_series(1, 200000) g;
ANALYZE index_demo;
\echo '=== WITHOUT index (Seq Scan)'
EXPLAIN ANALYZE SELECT * FROM index_demo WHERE email = 'user150000@mail.kg';
CREATE INDEX idx_demo_email ON index_demo (email);
ANALYZE index_demo;
\echo '=== WITH index (Index Scan)'
EXPLAIN ANALYZE SELECT * FROM index_demo WHERE email = 'user150000@mail.kg';
DROP TABLE index_demo;

-- Indexes used by the project
CREATE INDEX IF NOT EXISTS idx_app_seeker ON applications (seeker_id);
CREATE INDEX IF NOT EXISTS idx_jobs_company ON jobs (company_id);
CREATE INDEX IF NOT EXISTS idx_jobs_open ON jobs (deadline) WHERE status = 'open';
