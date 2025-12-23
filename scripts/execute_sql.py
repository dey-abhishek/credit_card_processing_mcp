"""
Script to execute SQL statements in Databricks
"""

import os
import requests
import time
import sys
from typing import Optional, Dict, Any


def get_databricks_config():
    """Get Databricks configuration from environment variables"""
    host = os.getenv("DATABRICKS_HOST")
    token = os.getenv("DATABRICKS_TOKEN")
    http_path = os.getenv("DATABRICKS_HTTP_PATH")
    
    if not host or not token:
        raise ValueError(
            "Missing DATABRICKS_HOST or DATABRICKS_TOKEN. "
            "Please run: source setup_env.sh"
        )
    
    if not http_path:
        raise ValueError(
            "Missing DATABRICKS_HTTP_PATH. "
            "Please run: source setup_env.sh"
        )
    
    # Extract warehouse ID from http_path
    # http_path format: /sql/1.0/warehouses/{warehouse_id}
    warehouse_id = http_path.split("/")[-1]
    
    return {
        "host": host,
        "token": token,
        "http_path": http_path,
        "warehouse_id": warehouse_id,
        "base_url": f"https://{host}"
    }


def execute_sql(sql: str, config: Dict[str, Any]) -> Dict[str, Any]:
    """
    Execute SQL statement using Databricks SQL API
    
    Args:
        sql: SQL statement to execute
        config: Databricks configuration dict
    
    Returns:
        API response as dictionary
    """
    sql_endpoint = f"{config['base_url']}/api/2.0/sql/statements"
    
    headers = {
        "Authorization": f"Bearer {config['token']}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "warehouse_id": config["warehouse_id"],
        "statement": sql,
        "wait_timeout": "30s",  # Must be between 5-50 seconds
        "on_wait_timeout": "CANCEL"
    }
    
    try:
        # Submit SQL statement
        response = requests.post(sql_endpoint, headers=headers, json=payload, timeout=120)
        response.raise_for_status()
        result = response.json()
        
        # Check if statement is still running
        if "statement_id" in result:
            statement_id = result["statement_id"]
            status = result.get("status", {}).get("state", "UNKNOWN")
            
            # Poll for completion if still running
            while status in ["PENDING", "RUNNING"]:
                time.sleep(1)
                status_response = requests.get(
                    f"{sql_endpoint}/{statement_id}",
                    headers=headers,
                    timeout=30
                )
                status_response.raise_for_status()
                result = status_response.json()
                status = result.get("status", {}).get("state", "UNKNOWN")
        
        return result
    except requests.exceptions.RequestException as e:
        print(f"❌ Error executing SQL: {e}")
        if hasattr(e, 'response') and e.response is not None:
            print(f"Response: {e.response.text}")
        raise


def execute_sql_file(sql_file: str):
    """
    Execute SQL statements from a file
    
    Args:
        sql_file: Path to SQL file
    """
    print("=" * 60)
    print(f"Executing SQL from: {sql_file}")
    print("=" * 60)
    
    # Get configuration
    try:
        config = get_databricks_config()
    except ValueError as e:
        print(f"❌ {e}")
        sys.exit(1)
    
    print(f"\nConfiguration:")
    print(f"  Host: {config['host']}")
    print(f"  Warehouse ID: {config['warehouse_id']}")
    print()
    
    # Read SQL file
    if not os.path.exists(sql_file):
        print(f"❌ SQL file not found: {sql_file}")
        sys.exit(1)
    
    with open(sql_file, 'r') as f:
        sql_content = f.read()
    
    # Remove comments and split by semicolons
    lines = sql_content.split('\n')
    cleaned_lines = []
    for line in lines:
        # Remove full-line comments
        stripped = line.strip()
        if not stripped.startswith('--'):
            cleaned_lines.append(line)
    
    cleaned_sql = '\n'.join(cleaned_lines)
    
    # Split by semicolons, but keep multi-line statements together
    statements = []
    current_stmt = []
    for line in cleaned_sql.split('\n'):
        line = line.strip()
        if not line:
            continue
        current_stmt.append(line)
        if line.endswith(';'):
            stmt = ' '.join(current_stmt).rstrip(';').strip()
            if stmt:
                statements.append(stmt)
            current_stmt = []
    
    # Add any remaining statement
    if current_stmt:
        stmt = ' '.join(current_stmt).strip()
        if stmt:
            statements.append(stmt)
    
    if not statements:
        print("❌ No SQL statements found in file")
        print("SQL content preview:", sql_content[:200])
        sys.exit(1)
    
    print(f"Found {len(statements)} SQL statement(s)\n")
    
    # Execute each statement
    for i, statement in enumerate(statements, 1):
        if not statement:
            continue
            
        print(f"[{i}/{len(statements)}] Executing SQL statement...")
        print(f"SQL: {statement[:100]}..." if len(statement) > 100 else f"SQL: {statement}")
        
        try:
            result = execute_sql(statement, config)
            
            # Check result status
            if isinstance(result, dict):
                status = result.get("status", {})
                state = status.get("state", "UNKNOWN")
                
                if state == "SUCCEEDED":
                    print(f"✓ Statement {i} executed successfully")
                    if "result" in result:
                        result_data = result["result"]
                        if "data_array" in result_data:
                            print(f"  Rows returned: {len(result_data['data_array'])}")
                elif state == "FAILED":
                    error = status.get("error", {})
                    print(f"❌ Statement {i} failed: {error.get('message', 'Unknown error')}")
                else:
                    print(f"⚠ Statement {i} status: {state}")
            else:
                print(f"✓ Statement {i} executed")
                
        except Exception as e:
            print(f"❌ Error executing statement {i}: {e}")
            continue
        
        print()
    
    print("=" * 60)
    print("SQL execution complete!")
    print("=" * 60)


def execute_sql_string(sql: str, description: str = "SQL statement"):
    """
    Execute a SQL string directly
    
    Args:
        sql: SQL statement string
        description: Description of what the SQL does
    """
    print(f"Executing: {description}")
    print("=" * 60)
    
    try:
        config = get_databricks_config()
    except ValueError as e:
        print(f"❌ {e}")
        sys.exit(1)
    
    try:
        result = execute_sql(sql, config)
        
        if isinstance(result, dict):
            status = result.get("status", {})
            state = status.get("state", "UNKNOWN")
            
            if state == "SUCCEEDED":
                print(f"✓ {description} executed successfully")
                return True
            elif state == "FAILED":
                error = status.get("error", {})
                print(f"❌ {description} failed: {error.get('message', 'Unknown error')}")
                return False
            else:
                print(f"⚠ {description} status: {state}")
                return False
        else:
            print(f"✓ {description} executed")
            return True
            
    except Exception as e:
        print(f"❌ Error: {e}")
        return False


if __name__ == "__main__":
    import argparse
    
    parser = argparse.ArgumentParser(description="Execute SQL in Databricks")
    parser.add_argument(
        "sql_file",
        nargs="?",
        help="Path to SQL file to execute"
    )
    parser.add_argument(
        "--sql",
        help="SQL statement to execute directly"
    )
    parser.add_argument(
        "--description",
        default="SQL statement",
        help="Description of SQL statement"
    )
    
    args = parser.parse_args()
    
    if args.sql_file:
        execute_sql_file(args.sql_file)
    elif args.sql:
        execute_sql_string(args.sql, args.description)
    else:
        print("Please provide either a SQL file or --sql argument")
        sys.exit(1)

