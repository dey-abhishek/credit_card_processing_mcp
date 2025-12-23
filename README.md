# Credit Card Payment Processing - MCP Demo

Complete credit card payment processing pipeline built with Databricks, Unity Catalog, dbt, and Model Context Protocol (MCP).

## 🎯 Project Overview

This project demonstrates a production-ready data pipeline for credit card payment processing using:
- **Databricks SQL** for data warehousing
- **Unity Catalog** for data governance
- **dbt** for data transformations
- **MCP (Model Context Protocol)** for AI-ready data access
- **Medallion Architecture** (Bronze → Silver → Gold)

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     ad_demo_catalog                              │
├─────────────────────────────────────────────────────────────────┤
│  BRONZE (Raw Data) - 12 Tables with CLUSTER BY                  │
│  SILVER (Transformed) - 11 Views (9 staging + 2 intermediate)   │
│  GOLD (Analytics) - 7 Tables with CLUSTER BY                    │
└─────────────────────────────────────────────────────────────────┘
```

## ✨ Features

- ✅ **30 Data Objects**: 12 bronze tables, 11 silver views, 7 gold tables
- ✅ **CLUSTER BY**: All tables optimized with auto clustering
- ✅ **Medallion Architecture**: Bronze → Silver → Gold layers
- ✅ **MCP Integration**: AI-ready data access via Model Context Protocol
- ✅ **Unity Catalog**: Three-level namespace with volumes
- ✅ **Dashboard Ready**: 15 pre-built SQL queries for visualization
- ✅ **Synthetic Data**: 10,000+ transactions with realistic patterns

## 🚀 Quick Start

### Prerequisites

- Databricks workspace with SQL Warehouse
- Python 3.11+ (3.14 not recommended due to compatibility)
- Databricks CLI (optional)

### Setup

1. **Clone the repository**
```bash
git clone https://github.com/dey-abhishek/credit_card_processing_mcp.git
cd credit_card_processing_mcp
```

2. **Set up Python environment**
```bash
python3.13 -m venv venv
source venv/bin/activate
pip install dbt-databricks pandas faker requests
```

3. **Configure Databricks connection**
```bash
cp setup_env.sh.example setup_env.sh
# Edit setup_env.sh with your credentials
source setup_env.sh
```

4. **Create schemas**
```bash
python scripts/execute_sql.py scripts/create_schemas.sql
```

5. **Generate and load data**
```bash
python scripts/generate_mock_data.py
# Upload CSV files to Unity Catalog Volume via Databricks UI
python scripts/execute_sql.py scripts/create_and_load_bronze_tables.sql
```

6. **Run transformations**
```bash
# Create silver views
python scripts/execute_sql.py scripts/create_silver_staging_views.sql
python scripts/execute_sql.py scripts/create_silver_intermediate_views.sql

# Create gold tables
python scripts/execute_sql.py scripts/create_gold_dimensions.sql
python scripts/execute_sql.py scripts/create_gold_facts.sql
python scripts/execute_sql.py scripts/create_gold_analytics.sql
```

7. **Test MCP queries**
```bash
python scripts/execute_mcp_queries_final.py
```

## 📊 Data Model

### Bronze Layer (Raw Data)
- `transactions` - Credit card transactions
- `statements` - Monthly statements
- `balances` - Daily balances
- `limits` - Credit limits
- `rewards` - Reward points
- `interest_rates` - Interest rates
- `fees` - Fees charged
- `payments` - Customer payments
- `disputes` - Transaction disputes
- `returns` - Product returns
- `refunds` - Refunds processed
- `reversals` - Transaction reversals

### Silver Layer (Cleaned & Transformed)
- 9 staging views (`stg_*`)
- 2 intermediate views (`int_transaction_summary`, `int_daily_card_activity`)

### Gold Layer (Business-Ready Analytics)
- `dim_date` - Date dimension
- `dim_card` - Card dimension with utilization
- `fct_payment_processing` - Payment processing metrics
- `fct_payment_reconciliation` - Reconciliation analysis
- `fct_payment_settlement` - Settlement tracking
- `fct_payment_analytics` - Combined analytics
- `dashboard_metrics` - Pre-aggregated dashboard data

## 🤖 MCP Integration

This project demonstrates three approaches to Databricks access:

### 1. REST API (Production)
```python
# Direct SQL execution
response = requests.post(f"{base_url}/api/2.0/sql/statements", ...)
```

### 2. Databricks CLI (Operations)
```bash
# File uploads
databricks fs cp data.csv /Volumes/catalog/schema/volume/
```

### 3. MCP (AI Integration)
```python
# JSON-RPC 2.0 protocol
payload = {
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
        "name": "execute_sql",
        "arguments": {"query": sql}
    }
}
```

**MCP Tools Available:**
- `execute_sql` - Full SQL execution
- `execute_sql_read_only` - Read-only queries
- `poll_sql_result` - Poll long-running queries

## 📈 Dashboard

15 pre-built queries for creating a Databricks SQL Dashboard:

1. Total transactions counter
2. Daily transaction trends
3. Processing status distribution
4. Top merchants by volume
5. Credit utilization distribution
6. Reconciliation status
7. Settlement overview
8. Dispute rate trends
9. Day of week analysis
10. Monthly trends
... and more!

See `DASHBOARD_SETUP_GUIDE.md` for detailed instructions.

## 📁 Project Structure

```
credit_card_payment_processing/
├── data/
│   └── raw/              # Generated CSV files
├── models/               # dbt models
│   ├── staging/          # Staging models
│   ├── intermediate/     # Intermediate models
│   └── marts/            # Gold layer models
├── scripts/
│   ├── generate_mock_data.py
│   ├── execute_sql.py
│   ├── execute_mcp_queries_final.py
│   └── dashboard_queries.sql
├── dbt_project.yml
├── profiles.yml
└── setup_env.sh
```

## 🎓 Documentation

- `PIPELINE_COMPLETE.md` - Complete pipeline documentation
- `CLUSTERING_COMPLETE.md` - Clustering configuration details
- `DASHBOARD_SETUP_GUIDE.md` - Dashboard creation guide
- `MCP_vs_CLI_vs_API.md` - When to use each approach
- `SSL_CERTIFICATE_ISSUE.md` - Troubleshooting SSL issues

## 🔧 Configuration

### Unity Catalog Setup
- Catalog: `ad_demo_catalog`
- Schemas: `bronze`, `silver`, `gold`
- Volume: `/Volumes/ad_demo_catalog/bronze/raw_volume`

### Clustering
All tables use `CLUSTER BY` for optimal performance:
- Bronze tables: Clustered by date columns
- Gold tables: Clustered by transaction_date or statement_date

## 🎯 Key Features Demonstrated

✅ **Medallion Architecture** - Bronze/Silver/Gold pattern  
✅ **Unity Catalog** - Three-level namespace with volumes  
✅ **CLUSTER BY** - Auto clustering for performance  
✅ **MCP Integration** - AI-ready data access  
✅ **dbt Best Practices** - Modular transformations  
✅ **REST API** - Production-grade SQL execution  
✅ **Databricks CLI** - File operations  

## 📊 Sample Queries

### Count transactions
```sql
SELECT COUNT(*) FROM ad_demo_catalog.bronze.transactions;
-- Result: 10,000 rows
```

### Top merchants
```sql
SELECT merchant_id, SUM(net_amount_after_adjustments) as total
FROM ad_demo_catalog.gold.fct_payment_analytics
GROUP BY merchant_id
ORDER BY total DESC
LIMIT 5;
```

### Dashboard metrics
```sql
SELECT * FROM ad_demo_catalog.gold.dashboard_metrics
WHERE metric_type = 'daily_processing'
ORDER BY metric_date DESC;
```

## 🐛 Troubleshooting

### SSL Certificate Error
If you encounter SSL errors during pip install:
```bash
# Install Python certificates
/Applications/Python\ 3.*/Install\ Certificates.command
```

### dbt Connection Issues
```bash
# Test connection
source setup_env.sh
dbt debug --profiles-dir .
```

See `SSL_CERTIFICATE_ISSUE.md` for more details.

## 🤝 Contributing

This is a demonstration project. Feel free to fork and adapt for your use case.

## 📝 License

MIT License - See LICENSE file for details

## 🙏 Acknowledgments

- Built with Databricks, Unity Catalog, and dbt
- Demonstrates Model Context Protocol (MCP) integration
- Follows data engineering best practices

## 📧 Contact

For questions or feedback, please open an issue on GitHub.

---

**⭐ Star this repo if you found it helpful!**
# credit_card_processing_mcp
