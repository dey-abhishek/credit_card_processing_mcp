-- Load data from Unity Catalog Volume into tables
-- Run this in Databricks SQL Editor after uploading CSV files to the volume

-- Create bronze schema if it doesn't exist
CREATE SCHEMA IF NOT EXISTS ad_demo_catalog.bronze;

-- Create silver schema if it doesn't exist
CREATE SCHEMA IF NOT EXISTS ad_demo_catalog.silver;

-- Create gold schema if it doesn't exist
CREATE SCHEMA IF NOT EXISTS ad_demo_catalog.gold;

-- Load transactions
COPY INTO ad_demo_catalog.bronze.transactions
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/transactions.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load statements
COPY INTO ad_demo_catalog.bronze.statements
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/statements.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load balances
COPY INTO ad_demo_catalog.bronze.balances
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/balances.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load limits
COPY INTO ad_demo_catalog.bronze.limits
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/limits.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load rewards
COPY INTO ad_demo_catalog.bronze.rewards
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/rewards.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load interest_rates
COPY INTO ad_demo_catalog.bronze.interest_rates
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/interest_rates.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load fees
COPY INTO ad_demo_catalog.bronze.fees
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/fees.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load payments
COPY INTO ad_demo_catalog.bronze.payments
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/payments.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load disputes
COPY INTO ad_demo_catalog.bronze.disputes
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/disputes.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load returns
COPY INTO ad_demo_catalog.bronze.returns
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/returns.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load refunds
COPY INTO ad_demo_catalog.bronze.refunds
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/refunds.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Load reversals
COPY INTO ad_demo_catalog.bronze.reversals
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/reversals.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Verify data was loaded
SELECT 'transactions' as table_name, COUNT(*) as row_count FROM ad_demo_catalog.bronze.transactions
UNION ALL
SELECT 'statements', COUNT(*) FROM ad_demo_catalog.bronze.statements
UNION ALL
SELECT 'balances', COUNT(*) FROM ad_demo_catalog.bronze.balances
UNION ALL
SELECT 'limits', COUNT(*) FROM ad_demo_catalog.bronze.limits
UNION ALL
SELECT 'rewards', COUNT(*) FROM ad_demo_catalog.bronze.rewards
UNION ALL
SELECT 'interest_rates', COUNT(*) FROM ad_demo_catalog.bronze.interest_rates
UNION ALL
SELECT 'fees', COUNT(*) FROM ad_demo_catalog.bronze.fees
UNION ALL
SELECT 'payments', COUNT(*) FROM ad_demo_catalog.bronze.payments
UNION ALL
SELECT 'disputes', COUNT(*) FROM ad_demo_catalog.bronze.disputes
UNION ALL
SELECT 'returns', COUNT(*) FROM ad_demo_catalog.bronze.returns
UNION ALL
SELECT 'refunds', COUNT(*) FROM ad_demo_catalog.bronze.refunds
UNION ALL
SELECT 'reversals', COUNT(*) FROM ad_demo_catalog.bronze.reversals
ORDER BY table_name;

