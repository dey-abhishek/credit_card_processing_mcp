-- Create all staging views in silver schema
-- These are the dbt staging models converted to raw SQL

-- Staging: Transactions
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_transactions AS
SELECT
    transaction_id,
    merchant_id,
    card_number,
    transaction_amount,
    transaction_date,
    transaction_type,
    status,
    currency_code
FROM ad_demo_catalog.bronze.transactions
WHERE transaction_id IS NOT NULL;

-- Staging: Statements
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_statements AS
SELECT
    statement_id,
    card_number,
    statement_date,
    opening_balance,
    closing_balance
FROM ad_demo_catalog.bronze.statements
WHERE statement_id IS NOT NULL;

-- Staging: Balances
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_balances AS
SELECT
    balance_id,
    card_number,
    balance_date,
    current_balance,
    available_credit
FROM ad_demo_catalog.bronze.balances
WHERE balance_id IS NOT NULL;

-- Staging: Limits
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_limits AS
SELECT
    limit_id,
    card_number,
    credit_limit,
    effective_date
FROM ad_demo_catalog.bronze.limits
WHERE limit_id IS NOT NULL;

-- Staging: Payments
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_payments AS
SELECT
    payment_id,
    card_number,
    payment_amount,
    payment_date,
    payment_method
FROM ad_demo_catalog.bronze.payments
WHERE payment_id IS NOT NULL;

-- Staging: Fees
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_fees AS
SELECT
    fee_id,
    card_number,
    fee_type,
    fee_amount,
    fee_date
FROM ad_demo_catalog.bronze.fees
WHERE fee_id IS NOT NULL;

-- Staging: Disputes
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_disputes AS
SELECT
    dispute_id,
    transaction_id,
    card_number,
    dispute_reason,
    dispute_date,
    dispute_status
FROM ad_demo_catalog.bronze.disputes
WHERE dispute_id IS NOT NULL;

-- Staging: Refunds
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_refunds AS
SELECT
    refund_id,
    transaction_id,
    refund_amount,
    refund_date,
    refund_reason
FROM ad_demo_catalog.bronze.refunds
WHERE refund_id IS NOT NULL;

-- Staging: Reversals
CREATE OR REPLACE VIEW ad_demo_catalog.silver.stg_reversals AS
SELECT
    reversal_id,
    transaction_id,
    reversal_amount,
    reversal_date,
    reversal_reason
FROM ad_demo_catalog.bronze.reversals
WHERE reversal_id IS NOT NULL;

SELECT 'Staging views created' as status, 9 as view_count;

