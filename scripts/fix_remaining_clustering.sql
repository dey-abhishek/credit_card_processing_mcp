-- Fix clustering for remaining tables

-- Cluster rewards by reward_date (correct column name)
ALTER TABLE ad_demo_catalog.bronze.rewards CLUSTER BY (reward_date);

-- Cluster transactions by transaction_date
ALTER TABLE ad_demo_catalog.bronze.transactions CLUSTER BY (transaction_date);

