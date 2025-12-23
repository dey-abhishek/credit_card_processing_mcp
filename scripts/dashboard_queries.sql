-- ========================================
-- Credit Card Payment Processing Dashboard Queries
-- ========================================

-- Query 1: Daily Transaction Overview (Line Chart)
-- Shows daily transaction trends with processing status breakdown
SELECT 
    metric_date as Date,
    total_transactions as "Total Transactions",
    processed_transactions as "Processed",
    pending_transactions as "Pending",
    disputed_transactions as "Disputed",
    failed_transactions as "Failed"
FROM ad_demo_catalog.gold.dashboard_metrics
WHERE metric_type = 'daily_processing'
AND metric_date >= CURRENT_DATE - INTERVAL 30 DAYS
ORDER BY metric_date;

-- Query 2: Transaction Amount Overview (Area Chart)
-- Shows daily transaction amounts and trends
SELECT 
    metric_date as Date,
    total_net_amount as "Total Amount",
    avg_transaction_amount as "Average Transaction",
    total_refund_amount as "Refunds",
    total_reversal_amount as "Reversals"
FROM ad_demo_catalog.gold.dashboard_metrics
WHERE metric_type = 'daily_processing'
AND metric_date >= CURRENT_DATE - INTERVAL 30 DAYS
ORDER BY metric_date;

-- Query 3: Processing Status Summary (Pie Chart)
-- Current processing status distribution
SELECT 
    processing_status as "Status",
    COUNT(*) as "Count"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS
GROUP BY processing_status
ORDER BY COUNT(*) DESC;

-- Query 4: Top 10 Merchants by Volume (Bar Chart)
-- Highest transaction volume merchants
SELECT 
    merchant_id as "Merchant ID",
    COUNT(*) as "Transaction Count",
    SUM(net_amount_after_adjustments) as "Total Amount"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS
GROUP BY merchant_id
ORDER BY SUM(net_amount_after_adjustments) DESC
LIMIT 10;

-- Query 5: Credit Utilization Distribution (Bar Chart)
-- Shows how many cards are in each utilization category
SELECT 
    utilization_category as "Utilization Category",
    COUNT(DISTINCT card_number) as "Number of Cards",
    AVG(credit_utilization_ratio * 100) as "Avg Utilization %"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS
GROUP BY utilization_category
ORDER BY 
    CASE utilization_category
        WHEN 'Low' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'High' THEN 3
    END;

-- Query 6: Reconciliation Status (Counter/Table)
-- Shows reconciliation health metrics
SELECT 
    reconciliation_status as "Status",
    COUNT(*) as "Statement Count",
    SUM(reconciliation_difference) as "Total Variance",
    AVG(reconciliation_difference) as "Avg Variance"
FROM ad_demo_catalog.gold.fct_payment_reconciliation
WHERE statement_date >= CURRENT_DATE - INTERVAL 30 DAYS
GROUP BY reconciliation_status
ORDER BY 
    CASE reconciliation_status
        WHEN 'reconciled' THEN 1
        WHEN 'minor_variance' THEN 2
        WHEN 'unreconciled' THEN 3
    END;

-- Query 7: Settlement Status Overview (Pie Chart)
-- Current settlement status distribution
SELECT 
    settlement_status as "Status",
    COUNT(*) as "Count",
    SUM(total_settled_transactions) as "Total Settled Amount"
FROM ad_demo_catalog.gold.fct_payment_settlement
WHERE statement_date >= CURRENT_DATE - INTERVAL 30 DAYS
GROUP BY settlement_status;

-- Query 8: Weekly Transaction Trends (Line Chart)
-- Weekly aggregated view
SELECT 
    DATE_TRUNC('week', transaction_date) as "Week",
    COUNT(*) as "Total Transactions",
    SUM(net_amount_after_adjustments) as "Total Amount",
    AVG(net_amount_after_adjustments) as "Average Transaction"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 90 DAYS
GROUP BY DATE_TRUNC('week', transaction_date)
ORDER BY "Week";

-- Query 9: Transaction Type Breakdown (Stacked Bar Chart)
-- Distribution of transaction types over time
SELECT 
    DATE_TRUNC('day', transaction_date) as "Date",
    transaction_type as "Transaction Type",
    COUNT(*) as "Count",
    SUM(transaction_amount) as "Amount"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 30 DAYS
GROUP BY DATE_TRUNC('day', transaction_date), transaction_type
ORDER BY "Date", transaction_type;

-- Query 10: Dispute Rate Trend (Line Chart)
-- Track dispute rates over time
SELECT 
    DATE_TRUNC('day', transaction_date) as "Date",
    COUNT(*) as "Total Transactions",
    SUM(CASE WHEN has_dispute THEN 1 ELSE 0 END) as "Disputed Transactions",
    (SUM(CASE WHEN has_dispute THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as "Dispute Rate %"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 30 DAYS
GROUP BY DATE_TRUNC('day', transaction_date)
ORDER BY "Date";

-- Query 11: Key Performance Indicators (Counter Widgets)
-- Total transactions (last 7 days)
SELECT COUNT(*) as "Total Transactions"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS;

-- Total transaction amount (last 7 days)
SELECT SUM(net_amount_after_adjustments) as "Total Amount"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS;

-- Active cards (last 7 days)
SELECT COUNT(DISTINCT card_number) as "Active Cards"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS;

-- Average transaction amount (last 7 days)
SELECT AVG(net_amount_after_adjustments) as "Avg Transaction"
FROM ad_demo_catalog.gold.fct_payment_processing
WHERE transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS;

-- Query 12: Day of Week Analysis (Bar Chart)
-- Transaction patterns by day of week
SELECT 
    day_of_week as "Day of Week",
    day_type as "Day Type",
    COUNT(*) as "Transaction Count",
    SUM(net_amount_after_adjustments) as "Total Amount",
    AVG(net_amount_after_adjustments) as "Average Amount"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 30 DAYS
GROUP BY day_of_week, day_type
ORDER BY day_of_week;

-- Query 13: Monthly Trend (Line Chart)
-- Month-over-month comparison
SELECT 
    DATE_TRUNC('month', transaction_date) as "Month",
    COUNT(*) as "Total Transactions",
    SUM(net_amount_after_adjustments) as "Total Amount",
    COUNT(DISTINCT card_number) as "Unique Cards",
    COUNT(DISTINCT merchant_id) as "Unique Merchants"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 12 MONTHS
GROUP BY DATE_TRUNC('month', transaction_date)
ORDER BY "Month";

-- Query 14: Top Cards by Activity (Table)
-- Most active cards
SELECT 
    card_number as "Card Number",
    COUNT(*) as "Transaction Count",
    SUM(net_amount_after_adjustments) as "Total Amount",
    AVG(credit_utilization_ratio * 100) as "Avg Utilization %",
    MAX(utilization_category) as "Utilization Category"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 30 DAYS
GROUP BY card_number
ORDER BY COUNT(*) DESC
LIMIT 20;

-- Query 15: Seasonal Analysis (Bar Chart)
-- Transaction patterns by season
SELECT 
    season as "Season",
    COUNT(*) as "Transaction Count",
    SUM(net_amount_after_adjustments) as "Total Amount",
    AVG(net_amount_after_adjustments) as "Average Transaction"
FROM ad_demo_catalog.gold.fct_payment_analytics
WHERE transaction_date >= CURRENT_DATE - INTERVAL 365 DAYS
GROUP BY season
ORDER BY 
    CASE season
        WHEN 'Winter' THEN 1
        WHEN 'Spring' THEN 2
        WHEN 'Summer' THEN 3
        WHEN 'Fall' THEN 4
    END;
