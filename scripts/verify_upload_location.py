"""
Script to verify where files were uploaded and check available paths
"""

import os
import requests
import sys

def get_databricks_config():
    host = os.getenv("DATABRICKS_HOST")
    token = os.getenv("DATABRICKS_TOKEN")
    
    if not host or not token:
        raise ValueError("Missing DATABRICKS_HOST or DATABRICKS_TOKEN")
    
    return {
        "host": host,
        "token": token,
        "base_url": f"https://{host}"
    }

def list_files_via_api(config, path):
    """List files using Files API"""
    headers = {"Authorization": f"Bearer {config['token']}"}
    
    # Try Files API
    try:
        url = f"{config['base_url']}/api/2.0/fs/list-directory"
        payload = {"path": path}
        response = requests.post(url, headers=headers, json=payload, timeout=30)
        
        if response.status_code == 200:
            result = response.json()
            return result.get("files", [])
        else:
            print(f"Files API failed ({response.status_code}): {response.text[:200]}")
    except Exception as e:
        print(f"Error: {e}")
    
    return None

def main():
    config = get_databricks_config()
    
    # Try different paths
    paths_to_check = [
        "/Volumes/ad_demo_catalog/bronze/raw_volume",
        "/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments",
        "/Workspace/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments",
    ]
    
    print("Checking file locations...")
    for path in paths_to_check:
        print(f"\nChecking: {path}")
        files = list_files_via_api(config, path)
        if files:
            print(f"✓ Found {len(files)} items:")
            for f in files[:10]:
                print(f"  - {f.get('name', 'unknown')} ({f.get('size', 0)} bytes)")
            if len(files) > 10:
                print(f"  ... and {len(files) - 10} more")
        else:
            print("  No files found")

if __name__ == "__main__":
    main()

