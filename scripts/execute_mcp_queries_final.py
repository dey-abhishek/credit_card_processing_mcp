#!/usr/bin/env python3
"""
Execute SQL queries using Databricks MCP (Model Context Protocol) Server
This script demonstrates how to use the Databricks MCP SQL endpoint
"""

import os
import json
import requests
import time
from datetime import datetime

def get_mcp_config():
    """Get MCP configuration from environment"""
    host = os.getenv("DATABRICKS_HOST", ".......")
    token = os.getenv("DATABRICKS_TOKEN", "xxxxxxxxxxxxx")
    warehouse_id = os.getenv("DATABRICKS_HTTP_PATH", "/sql/1.0/warehouses/91d4afc22b34a3bd").split('/')[-1]
    mcp_url = os.getenv("DATABRICKS_MCP_URL", f"https://{host}/api/2.0/mcp/sql")
    
    return {
        "mcp_url": mcp_url,
        "base_url": f"https://{host}",
        "token": token,
        "warehouse_id": warehouse_id
    }

def call_mcp_tool(tool_name: str, arguments: dict, config: dict):
    """Call an MCP tool using JSON-RPC 2.0"""
    headers = {
        "Authorization": f"Bearer {config['token']}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "jsonrpc": "2.0",
        "id": int(time.time()),
        "method": "tools/call",
        "params": {
            "name": tool_name,
            "arguments": arguments
        }
    }
    
    response = requests.post(config['mcp_url'], headers=headers, json=payload, timeout=60)
    
    if response.status_code == 200:
        result = response.json()
        if 'error' in result:
            return None, result['error'].get('message')
        elif 'result' in result:
            return result['result'], None
    return None, f"HTTP {response.status_code}: {response.text[:200]}"

def get_statement_results(statement_id: str, config: dict):
    """Fetch results from a statement ID using Databricks SQL API"""
    headers = {"Authorization": f"Bearer {config['token']}"}
    
    # Get statement status and results
    url = f"{config['base_url']}/api/2.0/sql/statements/{statement_id}"
    response = requests.get(url, headers=headers, timeout=30)
    
    if response.status_code == 200:
        data = response.json()
        
        # Get column information from manifest
        manifest = data.get('manifest', {})
        schema = manifest.get('schema', {})
        columns = schema.get('columns', [])
        
        # Get result data
        result = data.get('result', {})
        rows = result.get('data_array', [])
        
        return rows, columns
    
    return None, None

def execute_mcp_sql(query: str, config: dict):
    """Execute SQL via MCP and fetch results"""
    print(f"\n{'─'*60}")
    print(f"Query: {query[:80]}{'...' if len(query) > 80 else ''}")
    print(f"{'─'*60}")
    
    # Execute via MCP
    result, error = call_mcp_tool("execute_sql", {"query": query}, config)
    
    if error:
        print(f"❌ Error: {error}")
        return
    
    # Parse the result
    if isinstance(result, dict) and 'content' in result:
        content = result['content']
        for item in content:
            if item.get('type') == 'text':
                text = item.get('text', '')
                try:
                    # Parse JSON response
                    data = json.loads(text)
                    statement_id = data.get('statement_id')
                    status = data.get('status', {}).get('state')
                    
                    print(f"Status: {status}")
                    print(f"Statement ID: {statement_id}")
                    
                    if status == 'SUCCEEDED' and statement_id:
                        # Fetch actual results
                        rows, columns = get_statement_results(statement_id, config)
                        
                        if rows and columns:
                            print(f"\n✓ Results ({len(rows)} rows):")
                            print(f"{'─'*60}")
                            
                            # Print column headers
                            col_names = [col['name'] for col in columns]
                            print(" | ".join(col_names))
                            print("─" * 60)
                            
                            # Print rows
                            for row in rows[:10]:  # Limit to first 10 rows
                                print(" | ".join(str(v) for v in row))
                            
                            if len(rows) > 10:
                                print(f"... and {len(rows) - 10} more rows")
                        else:
                            print("✓ Query executed successfully (no results to display)")
                    
                except json.JSONDecodeError:
                    print(f"Response: {text[:200]}")

def main():
    """Run sample queries via MCP"""
    config = get_mcp_config()
    
    print("\n" + "="*60)
    print("DATABRICKS MCP SQL SERVER - QUERY EXECUTION")
    print("="*60)
    print(f"MCP Endpoint: {config['mcp_url']}")
    print(f"Timestamp: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("="*60)
    
    # Query 1: Count transactions
    print("\n\n📊 Query 1: Total transactions in bronze layer")
    execute_mcp_sql(
        "SELECT COUNT(*) as total_transactions FROM ad_demo_catalog.bronze.transactions",
        config
    )
    
    # Query 2: Dashboard metrics summary
    print("\n\n📊 Query 2: Dashboard metrics by type")
    execute_mcp_sql("""
        SELECT 
            metric_type,
            COUNT(*) as metric_count,
            SUM(total_transactions) as total_transactions
        FROM ad_demo_catalog.gold.dashboard_metrics
        GROUP BY metric_type
        ORDER BY metric_type
    """, config)
    
    # Query 3: Processing status breakdown
    print("\n\n📊 Query 3: Processing status breakdown")
    execute_mcp_sql("""
        SELECT 
            processing_status,
            COUNT(*) as count
        FROM ad_demo_catalog.gold.fct_payment_processing
        GROUP BY processing_status
        ORDER BY count DESC
    """, config)
    
    # Query 4: Top 5 merchants
    print("\n\n📊 Query 4: Top 5 merchants by transaction volume")
    execute_mcp_sql("""
        SELECT 
            merchant_id,
            COUNT(*) as transaction_count,
            ROUND(SUM(net_amount_after_adjustments), 2) as total_amount
        FROM ad_demo_catalog.gold.fct_payment_analytics
        GROUP BY merchant_id
        ORDER BY total_amount DESC
        LIMIT 5
    """, config)
    
    # Query 5: Credit utilization
    print("\n\n📊 Query 5: Credit utilization summary")
    execute_mcp_sql("""
        SELECT 
            utilization_category,
            COUNT(DISTINCT card_number) as card_count,
            ROUND(AVG(credit_utilization_ratio * 100), 2) as avg_utilization_pct
        FROM ad_demo_catalog.gold.dim_card
        GROUP BY utilization_category
        ORDER BY utilization_category
    """, config)
    
    # Summary
    print("\n\n" + "="*60)
    print("✅ MCP QUERY EXECUTION COMPLETE")
    print("="*60)
    print(f"Executed 5 queries via MCP server")
    print(f"Endpoint: {config['mcp_url']}")
    print("="*60)

if __name__ == "__main__":
    main()

