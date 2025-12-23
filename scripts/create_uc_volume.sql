-- Create Unity Catalog Volume for storing raw CSV data files
-- Run this in Databricks SQL Editor

-- Create volume for raw data files in bronze schema
CREATE VOLUME IF NOT EXISTS ad_demo_catalog.bronze.raw_volume
COMMENT 'Volume for storing raw CSV data files for credit card payment processing';

-- Verify volume was created
DESCRIBE VOLUME ad_demo_catalog.bronze.raw_volume;

-- List volumes (optional)
-- SHOW VOLUMES IN ad_demo_catalog.bronze;
