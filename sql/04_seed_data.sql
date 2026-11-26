-- 1) Customers
INSERT INTO customer (full_name, email, phone)
SELECT 'Customer ' || g,
       'user' || g || '@mail.com',
       '9' || lpad((random()*999999999)::int::text, 9, '0')
FROM generate_series(1, 1000) g;

-- 2) One account for every customer that doesn't have one yet
INSERT INTO account (customer_id, account_type, balance)
SELECT c.customer_id,
       CASE WHEN random() < 0.7 THEN 'SAVINGS' ELSE 'CURRENT' END,
       round((random() * 200000 + 5000)::numeric, 2)
FROM customer c
WHERE NOT EXISTS (SELECT 1 FROM account a WHERE a.customer_id = c.customer_id);

-- 3) 1 million transactions over the last year
--    (trigger switched off during the bulk load so audit_log isn't flooded)
ALTER TABLE transaction DISABLE TRIGGER trg_audit_txn;

INSERT INTO transaction (from_account, to_account, amount, txn_time)
SELECT a[f],
       a[CASE WHEN t = f THEN f % n + 1 ELSE t END],
       amt,
       ts
FROM (
    SELECT 1 + floor(random() * n)::int AS f,
           1 + floor(random() * n)::int AS t,
           n, a,
           round((random() * 5000 + 10)::numeric, 2) AS amt,
           NOW() - (random() * 365 || ' days')::interval AS ts
    FROM (SELECT array_agg(account_id ORDER BY account_id) AS a,
                 count(*)::int AS n
          FROM account) x,
         generate_series(1, 1000000)
) s;

ALTER TABLE transaction ENABLE TRIGGER trg_audit_txn;

-- 4) Refresh planner statistics (important for EXPLAIN demos)
ANALYZE;
commit