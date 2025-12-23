# Upload CSV Files via Databricks UI

Since the API upload is having path format issues, here's the easiest way to upload files:

## Step 1: Generate CSV Files (Already Done ✅)

CSV files are in: `data/raw/`

## Step 2: Upload via Databricks UI

1. Go to your Databricks workspace: https://e2-demo-field-eng.cloud.databricks.com
2. Click **Data** in the left sidebar
3. Navigate to **Volumes** → `ad_demo_catalog` → `bronze` → `raw_volume`
4. Click **Upload Files** button
5. Create a new folder called `credit_card_payments` (if it doesn't exist)
6. Select all CSV files from `data/raw/` directory:
   - transactions.csv
   - statements.csv
   - balances.csv
   - limits.csv
   - rewards.csv
   - interest_rates.csv
   - fees.csv
   - payments.csv
   - disputes.csv
   - returns.csv
   - refunds.csv
   - reversals.csv
7. Click **Upload**

## Step 3: Verify Files Are Uploaded

After upload, you should see files at:
`/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/`

## Step 4: Load Data into Bronze Tables

Once files are uploaded, run:
```bash
python scripts/execute_sql.py scripts/create_bronze_tables.sql
```

