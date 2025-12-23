#!/usr/bin/env python3
"""
Execute SQL queries using Databricks MCP (Model Context Protocol) Server
"""

import os
import json
import requests
from datetime import datetime

def get_mcp_config():
    """Get MCP configuration from environment"""
    host = os.getenv("DATABRICKS_HOST", "")
    token = os.getenv("DATABRICKS_TOKEN", "xxxxxxxxxxxxxxxxxxxxx")
    warehouse_id = os.getenv("DATABRICKS_HTTP_PATH", "/sql/1.0/warehouses/91d4afc22b34a3bd").split('/')[-1]
    mcp_url = os.getenv("DATABRICKS_MCP_URL", f"https://{host}/api/2.0/mcp/sql")
    
    return {
        "mcp_url": mcp_url,
        "token": token,
        "warehouse_id": warehouse_id
    }

def execute_mcp_query(sql_query: str, config: dict):
    """
    Execute a SQL query using Databricks MCP Server (JSON-RPC 2.0 protocol)
    
    Args:
        sql_query: SQL query to execute
        config: MCP configuration dictionary
    
    Returns:
        Query results
    """
    headers = {
        "Authorization": f"Bearer {config['token']}",
        "Content-Type": "application/json"
    }
    
    # MCP uses JSON-RPC 2.0 protocol
    # First, call the tools/call method to execute SQL
    payload = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {
            "name": "execute_query",
            "arguments": {
                "query": sql_query,
                "warehouse_id": config['warehouse_id']
            }
        }
    }
    
    print(f"\n{'='*60}")
    print(f"Executing via MCP: {config['mcp_url']}")
    print(f"{'='*60}")
    print(f"Query: {sql_query[:100]}...")
    
    try:
        # Execute query via MCP
        response = requests.post(
            config['mcp_url'],
            headers=headers,
            json=payload,
            timeout=60
        )
        
        print(f"Status Code: {response.status_code}")
        
        if response.status_code in [200, 201]:
            result = response.json()
            
            # Check for JSON-RPC error
            if 'error' in result:
                print(f"❌ MCP Error: {result['error'].get('message', 'Unknown error')}")
                print(f"Full response: {json.dumps(result, indent=2)}")
                return None
            
            # Success
            print(f"✓ Query executed successfully")
            
            # Extract results from JSON-RPC response
            if 'result' in result:
                print(f"Result: {json.dumps(result['result'], indent=2)[:500]}")
                return result['result']
            else:
                print(f"Response: {json.dumps(result, indent=2)[:500]}")
                return result
        else:
            print(f"❌ Query failed")
            print(f"Response: {response.text[:500]}")
            return None
            
    except Exception as e:
        print(f"❌ Error: {e}")
        return None

def main():
    """Run sample queries via MCP"""
    config = get_mcp_config()
    
    print("\n" + "="*60)
    print("DATABRICKS MCP SQL SERVER - QUERY EXECUTION")
    print("="*60)
    print(f"MCP Endpoint: {config['mcp_url']}")
    print(f"Warehouse ID: {config['warehouse_id']}")
    print("="*60)
    
    # First, list available tools
    print("\n\n📋 Listing available MCP tools...")
    headers = {
        "Authorization": f"Bearer {config['token']}",
        "Content-Type": "application/json"
    }
    
    # List tools using JSON-RPC
    list_payload = {
        "jsonrpc": "2.0",
        "id": 0,
        "method": "tools/list"
    }
    
    try:
        response = requests.post(config['mcp_url'], headers=headers, json=list_payload, timeout=30)
        if response.status_code == 200:
            result = response.json()
            if 'result' in result and 'tools' in result['result']:
                tools = result['result']['tools']
                print(f"\n✓ Found {len(tools)} available tools:")
                for tool in tools:
                    print(f"  - {tool.get('name', 'unknown')}: {tool.get('description', 'No description')}")
                
                # Find the SQL execution tool
                sql_tool_name = None
                for tool in tools:
                    tool_name = tool.get('name', '')
                    if 'sql' in tool_name.lower() or 'query' in tool_name.lower() or 'execute' in tool_name.lower():
                        sql_tool_name = tool_name
                        print(f"\n✓ Using tool: {sql_tool_name}")
                        print(f"  Description: {tool.get('description', 'N/A')}")
                        print(f"  Input schema: {json.dumps(tool.get('inputSchema', {}), indent=2)}")
                        break
                
                if not sql_tool_name:
                    print("\n❌ No SQL execution tool found in MCP server")
                    print("Available tools:", [t.get('name') for t in tools])
                    return
            else:
                print(f"❌ Unexpected response: {json.dumps(result, indent=2)}")
                return
        else:
            print(f"❌ Failed to list tools: {response.status_code}")
            print(response.text[:500])
            return
    except Exception as e:
        print(f"❌ Error listing tools: {e}")
        return
    
    # Now execute queries using the discovered tool
    print("\n\n" + "="*60)
    print("EXECUTING QUERIES")
    print("="*60)
    
    # Query 1: Count bronze tables
    print("\n\n📊 Query 1: Count rows in bronze.transactions")
    query1 = "SELECT COUNT(*) as total_transactions FROM ad_demo_catalog.bronze.transactions"
    execute_mcp_query_with_tool(query1, config, sql_tool_name)
    
    # Query 2: Dashboard metrics summary
    print("\n\n📊 Query 2: Dashboard metrics summary")
    query2 = """
    SELECT 
        metric_type,
        COUNT(*) as metric_count
    FROM ad_demo_catalog.gold.dashboard_metrics
    GROUP BY metric_type
    ORDER BY metric_type
    LIMIT 5
    """
    execute_mcp_query_with_tool(query2, config, sql_tool_name)
    
    # Summary
    print("\n\n" + "="*60)
    print("✅ MCP QUERY EXECUTION COMPLETE")
    print("="*60)
    print(f"Endpoint: {config['mcp_url']}")
    print("="*60)

def execute_mcp_query_with_tool(sql_query: str, config: dict, tool_name: str):
    """Execute query using the discovered tool name"""
    headers = {
        "Authorization": f"Bearer {config['token']}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {
            "name": tool_name,
            "arguments": {
                "query": sql_query  # Changed from 'sql' to 'query'
            }
        }
    }
    
    print(f"Query: {sql_query[:80]}...")
    
    try:
        response = requests.post(config['mcp_url'], headers=headers, json=payload, timeout=60)
        
        if response.status_code == 200:
            result = response.json()
            
            if 'error' in result:
                print(f"❌ Error: {result['error'].get('message')}")
            elif 'result' in result:
                print(f"✓ Success!")
                content = result['result']
                
                # Display results nicely
                if isinstance(content, list) and len(content) > 0:
                    if isinstance(content[0], dict) and 'type' in content[0] and content[0]['type'] == 'text':
                        # Extract text content
                        for item in content:
                            if item.get('type') == 'text':
                                print(f"\n{item.get('text', '')}")
                    else:
                        print(f"\nResult: {json.dumps(content, indent=2)[:500]}")
                else:
                    print(f"\nResult: {json.dumps(content, indent=2)[:500]}")
            else:
                print(f"Response: {json.dumps(result, indent=2)[:300]}")
        else:
            print(f"❌ HTTP {response.status_code}: {response.text[:200]}")
    except Exception as e:
        print(f"❌ Error: {e}")

if __name__ == "__main__":
    main()

