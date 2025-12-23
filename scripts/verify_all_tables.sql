-- Verify all tables and views
USE CATALOG ad_demo_catalog;

SHOW TABLES IN bronze;
SHOW VIEWS IN silver;
SHOW TABLES IN gold;

-- Count rows in gold tables
SELECT 'fct_payment_processing' as table_name, COUNT(*) as row_count FROM gold.fct_payment_processing
UNION ALL
SELECT 'fct_payment_reconciliation', COUNT(*) FROM gold.fct_payment_reconciliation
UNION ALL
SELECT 'fct_payment_settlement', COUNT(*) FROM gold.fct_payment_settlement
UNION ALL
SELECT 'fct_payment_analytics', COUNT(*) FROM gold.fct_payment_analytics
UNION ALL
SELECT 'dashboard_metrics', COUNT(*) FROM gold.dashboard_metrics
UNION ALL
SELECT 'dim_date', COUNT(*) FROM gold.dim_date
UNION ALL
SELECT 'dim_card', COUNT(*) FROM gold.dim_card
ORDER BY table_name;

