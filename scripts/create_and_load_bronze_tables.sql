-- Create bronze tables and load data using COPY INTO
-- This script creates empty tables first, then loads data

-- Create transactions table (schema will be inferred)
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.transactions
USING DELTA;

COPY INTO ad_demo_catalog.bronze.transactions
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/transactions.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create statements table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.statements
USING DELTA;

COPY INTO ad_demo_catalog.bronze.statements
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/statements.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create balances table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.balances
USING DELTA;

COPY INTO ad_demo_catalog.bronze.balances
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/balances.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create limits table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.limits
USING DELTA;

COPY INTO ad_demo_catalog.bronze.limits
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/limits.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create rewards table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.rewards
USING DELTA;

COPY INTO ad_demo_catalog.bronze.rewards
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/rewards.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create interest_rates table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.interest_rates
USING DELTA;

COPY INTO ad_demo_catalog.bronze.interest_rates
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/interest_rates.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create fees table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.fees
USING DELTA;

COPY INTO ad_demo_catalog.bronze.fees
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/fees.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create payments table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.payments
USING DELTA;

COPY INTO ad_demo_catalog.bronze.payments
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/payments.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create disputes table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.disputes
USING DELTA;

COPY INTO ad_demo_catalog.bronze.disputes
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/disputes.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create returns table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.returns
USING DELTA;

COPY INTO ad_demo_catalog.bronze.returns
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/returns.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create refunds table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.refunds
USING DELTA;

COPY INTO ad_demo_catalog.bronze.refunds
FROM '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/refunds.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- Create reversals table
CREATE TABLE IF NOT EXISTS ad_demo_catalog.bronze.reversals
USING DELTA;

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

