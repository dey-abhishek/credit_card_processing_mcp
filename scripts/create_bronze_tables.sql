-- Create bronze tables and load data from volume
-- This script uses CREATE TABLE AS SELECT to create tables and load data in one step

-- Load transactions
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.transactions AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/transactions.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load statements
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.statements AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/statements.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load balances
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.balances AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/balances.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load limits
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.limits AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/limits.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load rewards
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.rewards AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/rewards.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load interest_rates
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.interest_rates AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/interest_rates.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load fees
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.fees AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/fees.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load payments
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.payments AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/payments.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load disputes
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.disputes AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/disputes.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load returns
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.returns AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/returns.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load refunds
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.refunds AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/refunds.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

-- Load reversals
CREATE OR REPLACE TABLE ad_demo_catalog.bronze.reversals AS
SELECT * FROM read_files(
  '/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/reversals.csv',
  format => 'csv',
  header => true,
  inferSchema => true
);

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

