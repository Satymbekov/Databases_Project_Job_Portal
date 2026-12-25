-- SQL injection: the attack and the protection

-- UNSAFE: user input is glued into the SQL text
CREATE OR REPLACE FUNCTION find_user_unsafe(p_email TEXT)
RETURNS TABLE (email VARCHAR, full_name VARCHAR) AS $$
BEGIN
  RETURN QUERY EXECUTE
    'SELECT u.email, u.full_name FROM users u WHERE u.email = ''' || p_email || ''' ORDER BY u.user_id';
END $$ LANGUAGE plpgsql;

-- SAFE: the input is passed as a parameter, it is never read as SQL
CREATE OR REPLACE FUNCTION find_user_safe(p_email TEXT)
RETURNS TABLE (email VARCHAR, full_name VARCHAR) AS $$
BEGIN
  RETURN QUERY EXECUTE
    'SELECT u.email, u.full_name FROM users u WHERE u.email = $1' USING p_email;
END $$ LANGUAGE plpgsql;

\echo '=== 1. Normal input, unsafe function: one user'
SELECT * FROM find_user_unsafe('aliya@mail.kg');
\echo '=== 2. ATTACK, unsafe function: input  x'' OR ''1''=''1  returns users (first 5 shown)'
SELECT * FROM find_user_unsafe('x'' OR ''1''=''1') LIMIT 5;
SELECT COUNT(*) AS leaked_rows FROM find_user_unsafe('x'' OR ''1''=''1');
\echo '=== 3. Same ATTACK, safe function: 0 rows'
SELECT * FROM find_user_safe('x'' OR ''1''=''1');
\echo '=== 4. Prepared statement also protects: 0 rows'
PREPARE find_user (TEXT) AS SELECT email, full_name FROM users WHERE email = $1;
EXECUTE find_user ('x'' OR ''1''=''1');
DEALLOCATE find_user;

-- Do not leave the vulnerable function in the database
DROP FUNCTION find_user_unsafe(TEXT);
