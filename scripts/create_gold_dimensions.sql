-- Create dimension tables in gold schema with CLUSTER BY

-- Dimension: Date
CREATE OR REPLACE TABLE ad_demo_catalog.gold.dim_date
CLUSTER BY (date_day)
AS
SELECT DISTINCT
    DATE_TRUNC('day', transaction_date) as date_day,
    YEAR(transaction_date) as year,
    MONTH(transaction_date) as month,
    QUARTER(transaction_date) as quarter,
    WEEKOFYEAR(transaction_date) as week,
    DAYOFWEEK(transaction_date) as day_of_week,
    CASE 
        WHEN DAYOFWEEK(transaction_date) IN (1, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END as day_type,
    CASE 
        WHEN MONTH(transaction_date) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(transaction_date) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(transaction_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END as season
FROM ad_demo_catalog.bronze.transactions;

-- Dimension: Card
CREATE OR REPLACE TABLE ad_demo_catalog.gold.dim_card
CLUSTER BY (card_number)
AS
SELECT DISTINCT
    l.card_number,
    l.credit_limit,
    b.current_balance,
    CASE 
        WHEN l.credit_limit > 0 THEN (b.current_balance / l.credit_limit)
        ELSE 0
    END as credit_utilization_ratio,
    CASE 
        WHEN l.credit_limit > 0 AND (b.current_balance / l.credit_limit) > 0.9 THEN 'High'
        WHEN l.credit_limit > 0 AND (b.current_balance / l.credit_limit) > 0.7 THEN 'Medium'
        ELSE 'Low'
    END as utilization_category
FROM ad_demo_catalog.bronze.limits l
LEFT JOIN (
    SELECT card_number, current_balance
    FROM ad_demo_catalog.bronze.balances
    QUALIFY ROW_NUMBER() OVER (PARTITION BY card_number ORDER BY balance_date DESC) = 1
) b ON l.card_number = b.card_number;

SELECT 'Dimension tables created' as status, 2 as table_count;

