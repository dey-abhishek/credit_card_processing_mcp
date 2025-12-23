-- Add clustering to existing bronze tables
-- CLUSTER BY improves query performance by organizing data layout

-- Cluster transactions by date (most common query pattern)
ALTER TABLE ad_demo_catalog.bronze.transactions 
CLUSTER BY (transaction_date);

-- Cluster statements by date
ALTER TABLE ad_demo_catalog.bronze.statements 
CLUSTER BY (statement_date);

-- Cluster balances by date
ALTER TABLE ad_demo_catalog.bronze.balances 
CLUSTER BY (balance_date);

-- Cluster limits by effective date
ALTER TABLE ad_demo_catalog.bronze.limits 
CLUSTER BY (effective_date);

-- Cluster rewards by transaction date
ALTER TABLE ad_demo_catalog.bronze.rewards 
CLUSTER BY (transaction_date);

-- Cluster interest_rates by effective date
ALTER TABLE ad_demo_catalog.bronze.interest_rates 
CLUSTER BY (effective_date);

-- Cluster fees by fee date
ALTER TABLE ad_demo_catalog.bronze.fees 
CLUSTER BY (fee_date);

-- Cluster payments by payment date
ALTER TABLE ad_demo_catalog.bronze.payments 
CLUSTER BY (payment_date);

-- Cluster disputes by dispute date
ALTER TABLE ad_demo_catalog.bronze.disputes 
CLUSTER BY (dispute_date);

-- Cluster returns by return date
ALTER TABLE ad_demo_catalog.bronze.returns 
CLUSTER BY (return_date);

-- Cluster refunds by refund date
ALTER TABLE ad_demo_catalog.bronze.refunds 
CLUSTER BY (refund_date);

-- Cluster reversals by reversal date
ALTER TABLE ad_demo_catalog.bronze.reversals 
CLUSTER BY (reversal_date);

-- Verify clustering is enabled
SELECT table_catalog, table_schema, table_name, cluster_by_keys
FROM system.information_schema.tables
WHERE table_catalog = 'ad_demo_catalog'
  AND table_schema = 'bronze'
ORDER BY table_name;

