INSERT INTO customer (full_name, email)
VALUES ('Asha Rao','asha@mail.com'), ('Ravi Kumar','ravi@mail.com');

INSERT INTO account (customer_id, account_type, balance)
SELECT customer_id, 'SAVINGS', 10000
FROM customer WHERE email IN ('asha@mail.com','ravi@mail.com');

SELECT * FROM account;