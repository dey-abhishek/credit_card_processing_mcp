#!/usr/bin/env python3
"""
Test script to verify Databricks connection
Tests both MCP endpoint and SQL API endpoint
"""

import os
import requests
import json
import sys

def test_mcp_connection():
    """Test MCP SQL endpoint"""
    mcp_url = os.getenv("DATABRICKS_MCP_URL")
    token = os.getenv("DATABRICKS_TOKEN")
    
    if not mcp_url or not token:
        print("❌ Missing DATABRICKS_MCP_URL or DATABRICKS_TOKEN")
        return False
    
    print(f"\n📡 Testing MCP SQL endpoint: {mcp_url}")
    
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    # MCP protocol uses specific endpoints
    # This is a basic connectivity test
    try:
        # Try to access the MCP endpoint (exact API may vary)
        response = requests.get(
            mcp_url.replace("/api/2.0/mcp/sql", "/api/2.0/mcp"),
            headers=headers,
            timeout=10
        )
        print(f"   Status Code: {response.status_code}")
        if response.status_code == 200:
            print("   ✓ MCP endpoint accessible")
            return True
        elif response.status_code == 401:
            print("   ⚠ Authentication issue - check token")
            return False
        elif response.status_code == 404:
            print("   ⚠ Endpoint not found - may require different path")
            return False
        else:
            print(f"   ⚠ Unexpected status: {response.status_code}")
            print(f"   Response: {response.text[:200]}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"   ❌ Connection error: {e}")
        return False


def test_sql_api():
    """Test SQL API endpoint"""
    host = os.getenv("DATABRICKS_HOST")
    http_path = os.getenv("DATABRICKS_HTTP_PATH")
    token = os.getenv("DATABRICKS_TOKEN")
    
    if not all([host, http_path, token]):
        print("❌ Missing required SQL API environment variables")
        return False
    
    sql_url = f"https://{host}/api/2.0/sql/statements"
    
    print(f"\n📡 Testing SQL API endpoint: {sql_url}")
    print(f"   HTTP Path: {http_path}")
    
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    # Test with a simple query
    payload = {
        "warehouse_id": http_path.split("/")[-1],  # Extract warehouse ID
        "statement": "SELECT 1 as test",
        "wait_timeout": "10s"
    }
    
    try:
        response = requests.post(sql_url, headers=headers, json=payload, timeout=30)
        print(f"   Status Code: {response.status_code}")
        
        if response.status_code == 200:
            result = response.json()
            print("   ✓ SQL API connection successful")
            if "result" in result:
                print(f"   ✓ Query executed successfully")
                return True
            return True
        elif response.status_code == 401:
            print("   ❌ Authentication failed - check token")
            print(f"   Response: {response.text[:200]}")
            return False
        elif response.status_code == 400:
            # May need different payload format
            print(f"   ⚠ Bad request - checking response...")
            print(f"   Response: {response.text[:300]}")
            return False
        else:
            print(f"   ⚠ Status: {response.status_code}")
            print(f"   Response: {response.text[:200]}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"   ❌ Connection error: {e}")
        return False


def check_environment():
    """Check if all required environment variables are set"""
    print("🔍 Checking environment variables...")
    
    required_vars = {
        "DATABRICKS_HOST": os.getenv("DATABRICKS_HOST"),
        "DATABRICKS_MCP_URL": os.getenv("DATABRICKS_MCP_URL"),
        "DATABRICKS_HTTP_PATH": os.getenv("DATABRICKS_HTTP_PATH"),
        "DATABRICKS_TOKEN": os.getenv("DATABRICKS_TOKEN")
    }
    
    all_set = True
    for var_name, var_value in required_vars.items():
        if var_value:
            print(f"   ✓ {var_name}: {var_value[:50]}..." if len(var_value) > 50 else f"   ✓ {var_name}: {var_value}")
        else:
            print(f"   ❌ {var_name}: not set")
            all_set = False
    
    return all_set


def main():
    print("=" * 60)
    print("Databricks Connection Test")
    print("=" * 60)
    
    # Check environment
    if not check_environment():
        print("\n❌ Please set all required environment variables")
        print("   Run: source setup_env.sh")
        sys.exit(1)
    
    # Test connections
    mcp_ok = test_mcp_connection()
    sql_ok = test_sql_api()
    
    print("\n" + "=" * 60)
    print("Summary:")
    print(f"  MCP Connection: {'✓ OK' if mcp_ok else '✗ Failed'}")
    print(f"  SQL API Connection: {'✓ OK' if sql_ok else '✗ Failed'}")
    
    if mcp_ok or sql_ok:
        print("\n✓ At least one connection method is working!")
        if sql_ok:
            print("  dbt should be able to connect using SQL API")
        sys.exit(0)
    else:
        print("\n❌ Connection tests failed")
        print("   Please check:")
        print("   1. Token is valid and not expired")
        print("   2. Network connectivity")
        print("   3. Warehouse is running")
        sys.exit(1)


if __name__ == "__main__":
    main()

