ALTER TABLE transactions
DROP CONSTRAINT IF EXISTS transactions_reference_key;

ALTER TABLE transactions
ADD CONSTRAINT uk_transactions_wallet_reference
UNIQUE (wallet_id, reference);
