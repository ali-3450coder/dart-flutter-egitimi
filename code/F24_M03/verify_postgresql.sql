\set ON_ERROR_STOP on
BEGIN;
CREATE SCHEMA training_f24_m03;
SET LOCAL search_path TO training_f24_m03;
\ir 001_accounts.sql

SAVEPOINT failed_transfer;
UPDATE accounts SET balance = balance - 4 WHERE id = 1;
\set ON_ERROR_STOP off
UPDATE accounts SET balance = -1 WHERE id = 2;
\set rejected :SQLSTATE
\set ON_ERROR_STOP on
ROLLBACK TO SAVEPOINT failed_transfer;
SELECT :'rejected' = '23514' AS expected_error \gset
\if :expected_error
\else
SELECT 1 / 0;
\endif
SELECT balance = 10 AS rollback_ok FROM accounts WHERE id = 1 \gset
\if :rollback_ok
\else
SELECT 1 / 0;
\endif

UPDATE accounts SET balance = balance - 4 WHERE id = 1;
UPDATE accounts SET balance = balance + 4 WHERE id = 2;
SELECT (SELECT balance FROM accounts WHERE id = 1) = 6
   AND (SELECT balance FROM accounts WHERE id = 2) = 4 AS transfer_ok \gset
\if :transfer_ok
\else
SELECT 1 / 0;
\endif

ROLLBACK;
\echo PostgreSQL denetimi geçti.
