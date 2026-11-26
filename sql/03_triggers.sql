CREATE OR REPLACE FUNCTION log_txn() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_log (table_name, action, record_id)
    VALUES ('transaction', TG_OP, NEW.txn_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_txn
AFTER INSERT ON transaction
FOR EACH ROW EXECUTE FUNCTION log_txn();