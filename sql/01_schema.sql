CREATE TABLE customer (
    customer_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(15),
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE account (
    account_id    SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL REFERENCES customer(customer_id),
    account_type  VARCHAR(10) CHECK (account_type IN ('SAVINGS','CURRENT')),
    balance       NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    status        VARCHAR(10) DEFAULT 'ACTIVE',
    opened_at     TIMESTAMP DEFAULT NOW()
);

CREATE TABLE beneficiary (
    beneficiary_id SERIAL PRIMARY KEY,
    owner_account  INT NOT NULL REFERENCES account(account_id),
    target_account INT NOT NULL REFERENCES account(account_id),
    added_at       TIMESTAMP DEFAULT NOW(),
    UNIQUE (owner_account, target_account)
);

CREATE TABLE transaction (
    txn_id        BIGSERIAL PRIMARY KEY,
    from_account  INT NOT NULL REFERENCES account(account_id),
    to_account    INT NOT NULL REFERENCES account(account_id),
    amount        NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    status        VARCHAR(10) DEFAULT 'SUCCESS',
    txn_time      TIMESTAMP DEFAULT NOW(),
    CHECK (from_account <> to_account)
);

CREATE TABLE fraud_alert (
    alert_id      SERIAL PRIMARY KEY,
    txn_id        BIGINT REFERENCES transaction(txn_id),
    rule_name     VARCHAR(50) NOT NULL,
    details       TEXT,
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE audit_log (
    log_id        BIGSERIAL PRIMARY KEY,
    table_name    VARCHAR(50),
    action        VARCHAR(10),
    record_id     BIGINT,
    changed_at    TIMESTAMP DEFAULT NOW()
);