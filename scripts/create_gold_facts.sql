-- Create fact tables in gold schema with CLUSTER BY

-- Fact: Payment Processing
CREATE OR REPLACE TABLE ad_demo_catalog.gold.fct_payment_processing
CLUSTER BY (transaction_date)
AS
SELECT
    t.transaction_id,
    t.merchant_id,
    t.card_number,
    t.transaction_date,
    t.transaction_type,
    t.status,
    CASE
        WHEN t.status = 'approved' THEN 'processed'
        WHEN t.status = 'pending' THEN 'pending'
        WHEN d.dispute_id IS NOT NULL THEN 'disputed'
        ELSE 'failed'
    END as processing_status,
    t.transaction_amount,
    CASE 
        WHEN t.transaction_type = 'sale' THEN t.transaction_amount
        ELSE -t.transaction_amount
    END as net_transaction_amount,
    t.transaction_amount - COALESCE(ref.refund_amount, 0) - COALESCE(rev.reversal_amount, 0) as net_amount_after_adjustments,
    COALESCE(ref.refund_amount, 0) as total_refunds,
    COALESCE(rev.reversal_amount, 0) as total_reversals,
    CASE WHEN d.dispute_id IS NOT NULL THEN TRUE ELSE FALSE END as has_dispute,
    ts.daily_total_transactions,
    ts.daily_total_payments,
    ts.daily_total_fees,
    ts.daily_transaction_amount - ts.daily_total_payments - ts.daily_total_fees as net_daily_activity
FROM ad_demo_catalog.bronze.transactions t
LEFT JOIN ad_demo_catalog.bronze.disputes d ON t.transaction_id = d.transaction_id
LEFT JOIN ad_demo_catalog.bronze.refunds ref ON t.transaction_id = ref.transaction_id
LEFT JOIN ad_demo_catalog.bronze.reversals rev ON t.transaction_id = rev.transaction_id
LEFT JOIN ad_demo_catalog.silver.int_transaction_summary ts 
    ON t.card_number = ts.card_number
    AND DATE_TRUNC('day', t.transaction_date) = ts.transaction_date_day;

-- Fact: Payment Reconciliation
CREATE OR REPLACE TABLE ad_demo_catalog.gold.fct_payment_reconciliation
CLUSTER BY (statement_date)
AS
SELECT
    s.statement_id,
    s.card_number,
    s.statement_date,
    s.opening_balance,
    s.closing_balance,
    COALESCE(ts.daily_total_transactions, 0) as total_transactions,
    COALESCE(ts.daily_transaction_amount, 0) as total_transaction_amount,
    COALESCE(ts.daily_total_payments, 0) as total_payments,
    COALESCE(ts.daily_total_fees, 0) as total_fees,
    s.closing_balance - s.opening_balance as balance_change,
    ABS(s.closing_balance - (s.opening_balance + COALESCE(ts.daily_transaction_amount, 0) - COALESCE(ts.daily_total_payments, 0) + COALESCE(ts.daily_total_fees, 0))) as reconciliation_difference,
    CASE
        WHEN ABS(s.closing_balance - (s.opening_balance + COALESCE(ts.daily_transaction_amount, 0) - COALESCE(ts.daily_total_payments, 0) + COALESCE(ts.daily_total_fees, 0))) < 0.01 THEN 'reconciled'
        WHEN ABS(s.closing_balance - (s.opening_balance + COALESCE(ts.daily_transaction_amount, 0) - COALESCE(ts.daily_total_payments, 0) + COALESCE(ts.daily_total_fees, 0))) < 10 THEN 'minor_variance'
        ELSE 'unreconciled'
    END as reconciliation_status
FROM ad_demo_catalog.bronze.statements s
LEFT JOIN (
    SELECT 
        card_number,
        DATE_TRUNC('month', transaction_date_day) as statement_month,
        SUM(daily_total_transactions) as daily_total_transactions,
        SUM(daily_transaction_amount) as daily_transaction_amount,
        SUM(daily_total_payments) as daily_total_payments,
        SUM(daily_total_fees) as daily_total_fees
    FROM ad_demo_catalog.silver.int_transaction_summary
    GROUP BY card_number, DATE_TRUNC('month', transaction_date_day)
) ts ON s.card_number = ts.card_number
    AND DATE_TRUNC('month', s.statement_date) = ts.statement_month;

-- Fact: Payment Settlement
CREATE OR REPLACE TABLE ad_demo_catalog.gold.fct_payment_settlement
CLUSTER BY (statement_date)
AS
SELECT
    s.statement_id,
    s.card_number,
    s.statement_date,
    s.closing_balance as statement_balance,
    COALESCE(p.total_payment_amount, 0) as total_settled_transactions,
    COALESCE(p.payment_count, 0) as settled_transaction_count,
    s.closing_balance - COALESCE(p.total_payment_amount, 0) as remaining_balance,
    CASE
        WHEN COALESCE(p.total_payment_amount, 0) >= s.closing_balance THEN 'settled'
        WHEN COALESCE(p.total_payment_amount, 0) > 0 THEN 'partially_settled'
        ELSE 'pending_settlement'
    END as settlement_status,
    CURRENT_TIMESTAMP() as settlement_processed_at
FROM ad_demo_catalog.bronze.statements s
LEFT JOIN (
    SELECT 
        card_number,
        DATE_TRUNC('month', payment_date) as payment_month,
        SUM(payment_amount) as total_payment_amount,
        COUNT(*) as payment_count
    FROM ad_demo_catalog.bronze.payments
    GROUP BY card_number, DATE_TRUNC('month', payment_date)
) p ON s.card_number = p.card_number
    AND DATE_TRUNC('month', s.statement_date) = p.payment_month;

SELECT 'Fact tables created' as status, 3 as table_count;

