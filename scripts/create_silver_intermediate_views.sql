-- Create intermediate views in silver schema

-- Intermediate: Transaction Summary
CREATE OR REPLACE VIEW ad_demo_catalog.silver.int_transaction_summary AS
SELECT
    t.card_number,
    DATE_TRUNC('day', t.transaction_date) as transaction_date_day,
    COUNT(DISTINCT t.transaction_id) as daily_total_transactions,
    SUM(t.transaction_amount) as daily_transaction_amount,
    COALESCE(SUM(p.payment_amount), 0) as daily_total_payments,
    COALESCE(SUM(f.fee_amount), 0) as daily_total_fees,
    COALESCE(SUM(ref.refund_amount), 0) as daily_total_refunds,
    COALESCE(SUM(rev.reversal_amount), 0) as daily_total_reversals
FROM ad_demo_catalog.silver.stg_transactions t
LEFT JOIN ad_demo_catalog.silver.stg_payments p 
    ON t.card_number = p.card_number 
    AND DATE_TRUNC('day', t.transaction_date) = DATE_TRUNC('day', p.payment_date)
LEFT JOIN ad_demo_catalog.silver.stg_fees f 
    ON t.card_number = f.card_number 
    AND DATE_TRUNC('day', t.transaction_date) = DATE_TRUNC('day', f.fee_date)
LEFT JOIN ad_demo_catalog.silver.stg_refunds ref 
    ON t.transaction_id = ref.transaction_id
LEFT JOIN ad_demo_catalog.silver.stg_reversals rev 
    ON t.transaction_id = rev.transaction_id
GROUP BY t.card_number, DATE_TRUNC('day', t.transaction_date);

-- Intermediate: Daily Card Activity
CREATE OR REPLACE VIEW ad_demo_catalog.silver.int_daily_card_activity AS
SELECT
    b.card_number,
    b.balance_date,
    b.current_balance,
    b.available_credit,
    l.credit_limit,
    CASE 
        WHEN l.credit_limit > 0 THEN (b.current_balance / l.credit_limit) * 100
        ELSE 0
    END as credit_utilization_pct,
    s.opening_balance,
    s.closing_balance,
    ts.daily_total_transactions,
    ts.daily_transaction_amount,
    ts.daily_total_payments,
    ts.daily_total_fees
FROM ad_demo_catalog.silver.stg_balances b
LEFT JOIN ad_demo_catalog.silver.stg_limits l 
    ON b.card_number = l.card_number
    AND b.balance_date >= l.effective_date
LEFT JOIN ad_demo_catalog.silver.stg_statements s 
    ON b.card_number = s.card_number
    AND DATE_TRUNC('month', b.balance_date) = DATE_TRUNC('month', s.statement_date)
LEFT JOIN ad_demo_catalog.silver.int_transaction_summary ts 
    ON b.card_number = ts.card_number
    AND b.balance_date = ts.transaction_date_day;

SELECT 'Intermediate views created' as status, 2 as view_count;

