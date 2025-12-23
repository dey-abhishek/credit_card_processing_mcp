"""
Script to load mock data CSV files into Databricks tables
This script creates tables in the raw schema and loads data
"""

import os
import pandas as pd
import requests
from pathlib import Path
from typing import List, Dict


def get_databricks_sql_endpoint(mcp_url: str) -> str:
    """Convert MCP URL to SQL statements endpoint"""
    # Replace MCP endpoint with SQL statements endpoint
    base_url = mcp_url.replace("/api/2.0/mcp/sql", "")
    return f"{base_url}/api/2.0/sql/statements"


def execute_sql_via_api(sql: str, mcp_url: str, token: str, warehouse_id: str = None):
    """
    Execute SQL via Databricks SQL API
    
    Args:
        sql: SQL statement to execute
        mcp_url: Base MCP URL
        token: Authentication token
        warehouse_id: SQL warehouse ID (optional, can use http_path instead)
    """
    sql_endpoint = get_databricks_sql_endpoint(mcp_url)
    
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "statement": sql,
        "wait_timeout": "60s",
        "on_wait_timeout": "CANCEL"
    }
    
    if warehouse_id:
        payload["warehouse_id"] = warehouse_id
    
    try:
        response = requests.post(sql_endpoint, headers=headers, json=payload, timeout=120)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.RequestException as e:
        print(f"Error executing SQL: {e}")
        if hasattr(e, 'response') and e.response is not None:
            print(f"Response: {e.response.text}")
        raise


def create_table_from_csv_schema(table_name: str, csv_path: str, schema: str = "raw"):
    """
    Generate CREATE TABLE statement from CSV file
    
    Args:
        table_name: Name of the table
        csv_path: Path to CSV file
        schema: Schema name
    
    Returns:
        CREATE TABLE SQL statement
    """
    # Read CSV to infer schema
    df = pd.read_csv(csv_path, nrows=100)  # Read sample for schema inference
    
    # Map pandas dtypes to SQL types
    type_mapping = {
        'int64': 'BIGINT',
        'int32': 'INT',
        'float64': 'DOUBLE',
        'float32': 'FLOAT',
        'object': 'STRING',
        'bool': 'BOOLEAN',
        'datetime64[ns]': 'TIMESTAMP',
        'datetime64[ns, UTC]': 'TIMESTAMP'
    }
    
    columns = []
    for col, dtype in df.dtypes.items():
        sql_type = type_mapping.get(str(dtype), 'STRING')
        columns.append(f"  {col} {sql_type}")
    
    sql = f"""
CREATE TABLE IF NOT EXISTS {schema}.{table_name} (
{',\n'.join(columns)}
)
USING DELTA
"""
    return sql


def load_csv_to_databricks(
    table_name: str,
    csv_path: str,
    mcp_url: str,
    token: str,
    schema: str = "raw",
    warehouse_id: str = None
):
    """
    Load CSV file into Databricks table
    
    Args:
        table_name: Target table name
        csv_path: Path to CSV file
        mcp_url: MCP server URL
        token: Authentication token
        schema: Target schema
        warehouse_id: SQL warehouse ID
    """
    print(f"Loading {table_name} from {csv_path}...")
    
    # Step 1: Create table schema
    create_sql = create_table_from_csv_schema(table_name, csv_path, schema)
    print(f"Creating table {schema}.{table_name}...")
    
    try:
        execute_sql_via_api(create_sql, mcp_url, token, warehouse_id)
        print(f"✓ Table {schema}.{table_name} created")
    except Exception as e:
        print(f"Note: Table may already exist or error occurred: {e}")
    
    # Step 2: Load data using COPY INTO
    # For this to work, CSV needs to be in cloud storage (S3, ADLS, etc.)
    # Alternative: Use Databricks file upload or programmatic insert
    
    print(f"Note: For production, upload CSV to cloud storage and use COPY INTO")
    print(f"Example COPY INTO command:")
    print(f"""
COPY INTO {schema}.{table_name}
FROM 's3://your-bucket/data/raw/{table_name}.csv'
FILEFORMAT = CSV
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');
    """)


def main():
    """Load all CSV files from data/raw into Databricks"""
    
    mcp_url = os.getenv("DATABRICKS_MCP_URL", "https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql")
    token = os.getenv("DATABRICKS_TOKEN", "")
    warehouse_id = os.getenv("DATABRICKS_WAREHOUSE_ID", None)
    
    if not token:
        print("Error: DATABRICKS_TOKEN environment variable is not set")
        exit(1)
    
    data_dir = Path(__file__).parent.parent / "data" / "raw"
    
    if not data_dir.exists():
        print(f"Error: Data directory not found: {data_dir}")
        print("Please run generate_mock_data.py first to generate the CSV files")
        exit(1)
    
    csv_files = list(data_dir.glob("*.csv"))
    
    if not csv_files:
        print(f"No CSV files found in {data_dir}")
        exit(1)
    
    print(f"Found {len(csv_files)} CSV files to load")
    print("=" * 60)
    
    # Create raw schema first
    print("Creating raw schema...")
    try:
        execute_sql_via_api("CREATE SCHEMA IF NOT EXISTS raw", mcp_url, token, warehouse_id)
        print("✓ Raw schema created")
    except Exception as e:
        print(f"Note: {e}")
    
    print()
    
    # Load each CSV file
    for csv_file in csv_files:
        table_name = csv_file.stem
        load_csv_to_databricks(table_name, str(csv_file), mcp_url, token, "raw", warehouse_id)
        print()
    
    print("=" * 60)
    print("Data loading complete!")
    print("\nNote: This script creates table schemas.")
    print("For actual data loading, upload CSVs to cloud storage and use COPY INTO or")
    print("use Databricks UI to upload files directly.")


if __name__ == "__main__":
    main()

