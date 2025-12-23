# Databricks Connection Setup Guide

This guide helps you set up the connection to Databricks MCP server and configure dbt.

## Prerequisites

1. **Databricks MCP Server URL**: `https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql`
2. **Personal Access Token (PAT)**: Generate one from Databricks User Settings

## Authentication Options

You have two options for authenticating with Databricks MCP SQL server:

### Option A: Personal Access Token (PAT) - Recommended for Quick Setup

1. Log in to Databricks workspace
2. Go to **User Settings** → **Access Tokens**
3. Click **Generate New Token**
4. Set expiration (recommended: 90 days for testing)
5. Copy the token (you won't see it again!)

**Note**: PAT authentication works for managed and external MCP servers, including SQL MCP.

### Option B: OAuth (Recommended for Production)

For OAuth authentication, you need to create an OAuth application with the following scopes for MCP Databricks SQL:

**Required Scopes for MCP Databricks SQL**:
- `mcp.sql`
- `sql.warehouses`
- `sql.statement-execution`

Or use `all-apis` for broader access (simpler but less secure).

See the [Databricks OAuth Scopes documentation](https://docs.databricks.com/aws/en/generative-ai/mcp/connect-external-services#configure-oauth-scopes) for details.

**Creating OAuth Application**:
1. In Databricks account console, go to **Settings** → **App Connections** → **Add connection**
2. Configure:
   - **Name**: `dbt-mcp-sql-client` (or your choice)
   - **Client type**: Public (uncheck "Generate a client secret" for simpler setup)
   - **Scopes**: Select `mcp.sql`, `sql.warehouses`, `sql.statement-execution` OR use `all-apis`
   - **Token expiration**: Set appropriate times
3. Save the **Client ID** (you'll need this)

## Step 2: Set Environment Variables

### For PAT Authentication (Option A):

Export the following environment variables in your terminal:

```bash
export DATABRICKS_MCP_URL="https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql"
export DATABRICKS_TOKEN="your-personal-access-token-here"
export DATABRICKS_HOST="e2-demo-field-eng.cloud.databricks.com"
```

### For OAuth Authentication (Option B):

If using OAuth, you'll need:
```bash
export DATABRICKS_MCP_URL="https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql"
export DATABRICKS_HOST="e2-demo-field-eng.cloud.databricks.com"
export DATABRICKS_OAUTH_CLIENT_ID="your-oauth-client-id"
# Optional if using confidential client:
export DATABRICKS_OAUTH_CLIENT_SECRET="your-oauth-client-secret"
```

**Note**: OAuth authentication requires an interactive flow to get the access token. For dbt, PAT is simpler.

## Step 3: Get SQL Warehouse HTTP Path

For dbt to work, you need the SQL Warehouse HTTP path:

1. In Databricks, go to **SQL Warehouses**
2. Select your warehouse (or create one)
3. Click on the warehouse name
4. Go to **Connection Details**
5. Copy the **HTTP Path** (looks like: `/sql/1.0/warehouses/abc123def456`)

Then set:
```bash
export DATABRICKS_HTTP_PATH="/sql/1.0/warehouses/your-warehouse-id"
```

## Step 4: Configure dbt Profile

The `profiles.yml` file uses environment variables. Make sure they're set:

```bash
# Verify environment variables are set
echo $DATABRICKS_HOST
echo $DATABRICKS_HTTP_PATH
echo $DATABRICKS_TOKEN
```

## Step 5: Test Connection

Test the dbt connection:

```bash
cd /Users/abhishek.dey/credit_card_payment_processing
dbt debug
```

This should show:
- ✓ Connection test: OK

## Step 6: Create Schemas

Run the setup script to create required schemas:

```bash
# First install requests if needed
pip install requests

# Run the setup script
python scripts/databricks_mcp_setup.py
```

Or manually create schemas in Databricks SQL:

```sql
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS intermediate;
CREATE SCHEMA IF NOT EXISTS marts;
```

## Step 7: Load Mock Data

After generating mock data, you can load it:

**Option A: Using Databricks UI**
1. Go to **Data** → **Create Table**
2. Upload CSV files or connect to external storage
3. Create tables in the `raw` schema

**Option B: Using COPY INTO (if data is in cloud storage)**
```sql
COPY INTO raw.transactions
FROM 's3://your-bucket/data/raw/transactions.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true');
```

**Option C: Using the Python script** (creates table schemas, manual data load needed)
```bash
python scripts/load_data_to_databricks.py
```

## Step 8: Run dbt Models

Once data is loaded, run dbt:

```bash
# Install dbt packages
dbt deps

# Run all models
dbt run

# Run specific models
dbt run --select staging.*
dbt run --select marts.payment_processing.*
```

## Troubleshooting

### Connection Issues

If `dbt debug` fails:
1. Verify token is valid and not expired
2. Check HTTP path is correct
3. Ensure SQL warehouse is running
4. Verify network access (if IP restrictions exist)

### Authentication Issues

If you get authentication errors:
1. Regenerate the Personal Access Token
2. Ensure token has proper permissions
3. Check workspace URL is correct

### SQL Execution Issues

If SQL execution fails:
1. Ensure schemas exist
2. Verify table permissions
3. Check SQL warehouse is active

## Using MCP Server Directly

For direct MCP queries (outside dbt), you can use the MCP server endpoint:

```python
import requests

headers = {
    "Authorization": "Bearer YOUR_TOKEN"
}

# Example: Query via MCP (exact API may vary)
response = requests.post(
    "https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql",
    headers=headers,
    json={"query": "SELECT 1"}
)
```

## Next Steps

1. ✅ Set environment variables
2. ✅ Test dbt connection
3. ✅ Create schemas
4. ✅ Generate and load mock data
5. ✅ Run dbt models
6. ✅ Create Databricks SQL Dashboard

