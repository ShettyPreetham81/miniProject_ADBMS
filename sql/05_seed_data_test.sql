SELECT count(*) FROM customer;      -- about 1002
SELECT count(*) FROM account;       -- about 1002
SELECT count(*) FROM transaction;   -- about 1,000,000 (plus any earlier test transfers)
SELECT * FROM transaction ORDER BY txn_time DESC LIMIT 5;