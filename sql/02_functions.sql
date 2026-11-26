CREATE OR REPLACE FUNCTION transfer_funds(p_from INT, p_to INT, p_amount NUMERIC)
RETURNS BIGINT AS $$
DECLARE
    v_balance NUMERIC;
    v_txn_id  BIGINT;
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Amount must be positive';
    END IF;

    -- lock source row so no one else can change it mid-transfer
    SELECT balance INTO v_balance
    FROM account WHERE account_id = p_from FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Source account % not found', p_from;
    END IF;
    IF v_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient funds';
    END IF;

    -- lock destination row
    PERFORM 1 FROM account WHERE account_id = p_to FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Destination account % not found', p_to;
    END IF;

    UPDATE account SET balance = balance - p_amount WHERE account_id = p_from;
    UPDATE account SET balance = balance + p_amount WHERE account_id = p_to;

    INSERT INTO transaction (from_account, to_account, amount)
    VALUES (p_from, p_to, p_amount)
    RETURNING txn_id INTO v_txn_id;

    RETURN v_txn_id;
END;
$$ LANGUAGE plpgsql;