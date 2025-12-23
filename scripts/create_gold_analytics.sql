-- Create analytics fact tables in gold schema with CLUSTER BY

-- Fact: Payment Analytics
CREATE OR REPLACE TABLE ad_demo_catalog.gold.fct_payment_analytics
CLUSTER BY (transaction_date)
AS
SELECT
    pp.transaction_id,
    pp.transaction_date,
    dd.date_day,
    dd.year,
    dd.month,
    dd.quarter,
    dd.week,
    dd.day_of_week,
    dd.day_type,
    dd.season,
    pp.card_number,
    cd.credit_limit,
    cd.current_balance,
    cd.credit_utilization_ratio,
    cd.utilization_category,
    pp.merchant_id,
    pp.transaction_type,
    pp.status,
    pp.processing_status,
    pp.transaction_amount,
    pp.net_transaction_amount,
    pp.net_amount_after_adjustments,
    pp.total_refunds,
    pp.total_reversals,
    pp.has_dispute,
    pp.daily_total_transactions,
    pp.daily_total_payments,
    pp.daily_total_fees,
    pp.net_daily_activity
FROM ad_demo_catalog.gold.fct_payment_processing pp
LEFT JOIN ad_demo_catalog.gold.dim_date dd 
    ON DATE_TRUNC('day', pp.transaction_date) = dd.date_day
LEFT JOIN ad_demo_catalog.gold.dim_card cd 
    ON pp.card_number = cd.card_number;

-- Dashboard Metrics
CREATE OR REPLACE TABLE ad_demo_catalog.gold.dashboard_metrics
CLUSTER BY (metric_date)
AS
-- Daily Processing Metrics
SELECT
    'daily_processing' as metric_type,
    DATE_TRUNC('day', transaction_date) as metric_date,
    COUNT(DISTINCT transaction_id) as total_transactions,
    COUNT(DISTINCT card_number) as unique_cards,
    COUNT(DISTINCT merchant_id) as unique_merchants,
    SUM(CASE WHEN processing_status = 'processed' THEN 1 ELSE 0 END) as processed_transactions,
    SUM(CASE WHEN processing_status = 'pending' THEN 1 ELSE 0 END) as pending_transactions,
    SUM(CASE WHEN processing_status = 'disputed' THEN 1 ELSE 0 END) as disputed_transactions,
    SUM(CASE WHEN processing_status = 'failed' THEN 1 ELSE 0 END) as failed_transactions,
    SUM(net_amount_after_adjustments) as total_net_amount,
    AVG(net_amount_after_adjustments) as avg_transaction_amount,
    SUM(total_refunds) as total_refund_amount,
    SUM(total_reversals) as total_reversal_amount
FROM ad_demo_catalog.gold.fct_payment_processing
GROUP BY DATE_TRUNC('day', transaction_date)

UNION ALL

-- Daily Reconciliation Metrics
SELECT
    'daily_reconciliation' as metric_type,
    statement_date as metric_date,
    SUM(total_transactions) as total_transactions,
    COUNT(DISTINCT card_number) as unique_cards,
    0 as unique_merchants,
    SUM(CASE WHEN reconciliation_status = 'reconciled' THEN 1 ELSE 0 END) as processed_transactions,
    SUM(CASE WHEN reconciliation_status = 'minor_variance' THEN 1 ELSE 0 END) as pending_transactions,
    0 as disputed_transactions,
    SUM(CASE WHEN reconciliation_status = 'unreconciled' THEN 1 ELSE 0 END) as failed_transactions,
    SUM(ABS(reconciliation_difference)) as total_net_amount,
    0 as avg_transaction_amount,
    0 as total_refund_amount,
    0 as total_reversal_amount
FROM ad_demo_catalog.gold.fct_payment_reconciliation
GROUP BY statement_date

UNION ALL

-- Daily Settlement Metrics
SELECT
    'daily_settlement' as metric_type,
    statement_date as metric_date,
    0 as total_transactions,
    COUNT(DISTINCT card_number) as unique_cards,
    0 as unique_merchants,
    SUM(CASE WHEN settlement_status = 'settled' THEN 1 ELSE 0 END) as processed_transactions,
    0 as pending_transactions,
    0 as disputed_transactions,
    SUM(CASE WHEN settlement_status = 'pending_settlement' THEN 1 ELSE 0 END) as failed_transactions,
    SUM(total_settled_transactions) as total_net_amount,
    AVG(total_settled_transactions) as avg_transaction_amount,
    0 as total_refund_amount,
    0 as total_reversal_amount
FROM ad_demo_catalog.gold.fct_payment_settlement
GROUP BY statement_date;

SELECT 'Analytics and dashboard tables created' as status, 2 as table_count;

