"""
Script to interact with Databricks MCP server and set up the environment
This script helps with:
1. Testing MCP server connection
2. Creating schemas
3. Loading data via SQL queries
"""

import os
import requests
from typing import Optional


class DatabricksMCPServer:
    """Client for Databricks MCP SQL Server"""
    
    def __init__(self, mcp_url: str, token: str):
        """
        Initialize the MCP server client
        
        Args:
            mcp_url: MCP server URL (e.g., https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql)
            token: Personal Access Token or OAuth token
        """
        self.mcp_url = mcp_url.rstrip('/')
        self.token = token
        self.headers = {
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json"
        }
    
    def execute_sql(self, sql_query: str, catalog: str = "main", schema: str = "default"):
        """
        Execute a SQL query via MCP server
        
        Args:
            sql_query: SQL query to execute
            catalog: Unity Catalog catalog name
            schema: Schema name
        
        Returns:
            Query results
        """
        # Note: Actual MCP server implementation may vary
        # This is a template based on MCP protocol
        
        # For SQL MCP, we might need to use a different endpoint
        # Check Databricks MCP documentation for exact API
        
        # Alternative: Use standard Databricks SQL API
        sql_endpoint = self.mcp_url.replace("/api/2.0/mcp/sql", "/api/2.0/sql/statements")
        
        payload = {
            "warehouse_id": os.getenv("DATABRICKS_WAREHOUSE_ID", ""),
            "statement": sql_query,
            "wait_timeout": "30s",
            "on_wait_timeout": "CANCEL"
        }
        
        try:
            response = requests.post(
                sql_endpoint,
                headers=self.headers,
                json=payload,
                timeout=60
            )
            response.raise_for_status()
            return response.json()
        except requests.exceptions.RequestException as e:
            print(f"Error executing SQL: {e}")
            if hasattr(e, 'response') and e.response is not None:
                print(f"Response: {e.response.text}")
            raise
    
    def create_schema(self, schema_name: str, catalog: str = "main"):
        """Create a schema if it doesn't exist"""
        sql = f"CREATE SCHEMA IF NOT EXISTS {catalog}.{schema_name}"
        return self.execute_sql(sql)
    
    def list_tables(self, schema_name: str = "raw", catalog: str = "main"):
        """List tables in a schema"""
        sql = f"SHOW TABLES IN {catalog}.{schema_name}"
        return self.execute_sql(sql)


def setup_databricks_schemas(mcp_url: str, token: str):
    """
    Set up required schemas in Databricks
    
    Args:
        mcp_url: MCP server URL
        token: Authentication token
    """
    client = DatabricksMCPServer(mcp_url, token)
    
    schemas = [
        "raw",
        "staging", 
        "intermediate",
        "marts"
    ]
    
    print("Creating schemas in Databricks...")
    for schema in schemas:
        try:
            result = client.create_schema(schema)
            print(f"✓ Created schema: {schema}")
        except Exception as e:
            print(f"✗ Error creating schema {schema}: {e}")
    
    print("\nSchema setup complete!")


if __name__ == "__main__":
    # Get configuration from environment variables
    mcp_url = os.getenv("DATABRICKS_MCP_URL", "https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql")
    token = os.getenv("DATABRICKS_TOKEN", "")
    
    if not token:
        print("Error: DATABRICKS_TOKEN environment variable is not set")
        print("Please set it with: export DATABRICKS_TOKEN='your-token-here'")
        exit(1)
    
    print(f"Connecting to Databricks MCP server: {mcp_url}")
    setup_databricks_schemas(mcp_url, token)

