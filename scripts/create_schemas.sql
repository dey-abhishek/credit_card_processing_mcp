-- Create required schemas in Unity Catalog
-- Run this in Databricks SQL Editor

-- Create bronze schema (for raw/landing data)
CREATE SCHEMA IF NOT EXISTS ad_demo_catalog.bronze
COMMENT 'Bronze layer: Raw and landing data';

-- Create silver schema (for cleaned/transformed data - staging and intermediate)
CREATE SCHEMA IF NOT EXISTS ad_demo_catalog.silver
COMMENT 'Silver layer: Cleaned and transformed data';

-- Create gold schema (for business/analytics data - marts)
CREATE SCHEMA IF NOT EXISTS ad_demo_catalog.gold
COMMENT 'Gold layer: Business-ready analytics data';

-- Verify schemas were created
SHOW SCHEMAS IN ad_demo_catalog;

