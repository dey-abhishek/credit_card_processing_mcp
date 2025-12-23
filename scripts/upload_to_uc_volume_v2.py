"""
Alternative script to upload CSV files to Databricks Unity Catalog Volumes
Using Workspace Files API with correct path format
"""

import os
import sys
import base64
import requests
from pathlib import Path
from typing import Optional, Dict, Any


def get_databricks_config():
    """Get Databricks configuration from environment variables"""
    host = os.getenv("DATABRICKS_HOST")
    token = os.getenv("DATABRICKS_TOKEN")
    
    if not host or not token:
        raise ValueError(
            "Missing DATABRICKS_HOST or DATABRICKS_TOKEN. "
            "Please run: source setup_env.sh"
        )
    
    return {
        "host": host,
        "token": token,
        "base_url": f"https://{host}"
    }


def upload_file_to_volume_workspace_api(
    local_file_path: str,
    volume_path: str,
    config: Dict[str, Any],
    overwrite: bool = True
) -> bool:
    """
    Upload file using Workspace Files API
    
    Args:
        local_file_path: Local file path
        volume_path: Volume path like "ad_demo_catalog/bronze/raw_volume/credit_card_payments/file.csv"
        config: Databricks config
        overwrite: Whether to overwrite
    """
    headers = {
        "Authorization": f"Bearer {config['token']}"
    }
    
    if not os.path.exists(local_file_path):
        print(f"❌ File not found: {local_file_path}")
        return False
    
    file_size = os.path.getsize(local_file_path)
    
    # Read file content and encode as base64
    with open(local_file_path, 'rb') as f:
        file_content = f.read()
    
    file_content_b64 = base64.b64encode(file_content).decode('utf-8')
    
    # Use Workspace Files API
    # API: POST /api/2.0/workspace-files/upload
    upload_url = f"{config['base_url']}/api/2.0/workspace-files/upload"
    
    payload = {
        "file_path": f"/Volumes/{volume_path}",
        "contents": file_content_b64,
        "overwrite": overwrite
    }
    
    try:
        response = requests.post(upload_url, headers=headers, json=payload, timeout=120)
        
        if response.status_code in [200, 201]:
            print(f"✓ Uploaded: {os.path.basename(local_file_path)} → {volume_path} ({file_size:,} bytes)")
            return True
        else:
            print(f"❌ Upload failed ({response.status_code}): {response.text[:300]}")
            return False
    except Exception as e:
        print(f"❌ Error: {e}")
        return False


def upload_file_to_volume_dbfs_api(
    local_file_path: str,
    volume_path: str,
    config: Dict[str, Any],
    overwrite: bool = True
) -> bool:
    """
    Upload file using DBFS API (alternative approach)
    """
    headers = {
        "Authorization": f"Bearer {config['token']}"
    }
    
    if not os.path.exists(local_file_path):
        print(f"❌ File not found: {local_file_path}")
        return False
    
    file_size = os.path.getsize(local_file_path)
    file_name = os.path.basename(local_file_path)
    
    # Read file content
    with open(local_file_path, 'rb') as f:
        file_content = f.read()
    
    # Use DBFS API with /Volumes path
    # API: POST /api/2.0/dbfs/put
    upload_url = f"{config['base_url']}/api/2.0/dbfs/put"
    
    dbfs_path = f"/Volumes/{volume_path}"
    
    payload = {
        "path": dbfs_path,
        "contents": base64.b64encode(file_content).decode('utf-8'),
        "overwrite": overwrite
    }
    
    try:
        response = requests.post(upload_url, headers=headers, json=payload, timeout=120)
        
        if response.status_code in [200, 201]:
            print(f"✓ Uploaded: {file_name} → {dbfs_path} ({file_size:,} bytes)")
            return True
        else:
            print(f"❌ Upload failed ({response.status_code}): {response.text[:300]}")
            return False
    except Exception as e:
        print(f"❌ Error: {e}")
        return False


def upload_file_to_volume_streaming(
    local_file_path: str,
    volume_path: str,
    config: Dict[str, Any],
    overwrite: bool = True
) -> bool:
    """
    Upload file using streaming API (for larger files)
    """
    headers = {
        "Authorization": f"Bearer {config['token']}"
    }
    
    if not os.path.exists(local_file_path):
        print(f"❌ File not found: {local_file_path}")
        return False
    
    file_size = os.path.getsize(local_file_path)
    file_name = os.path.basename(local_file_path)
    dbfs_path = f"/Volumes/{volume_path}"
    
    # Step 1: Create handle
    create_handle_url = f"{config['base_url']}/api/2.0/dbfs/create"
    create_payload = {
        "path": dbfs_path,
        "overwrite": overwrite
    }
    
    try:
        # Create handle
        response = requests.post(create_handle_url, headers=headers, json=create_payload, timeout=30)
        if response.status_code != 200:
            print(f"❌ Failed to create handle ({response.status_code}): {response.text[:200]}")
            return False
        
        handle = response.json().get("handle")
        if not handle:
            print(f"❌ No handle returned: {response.text}")
            return False
        
        # Step 2: Add data in chunks
        add_block_url = f"{config['base_url']}/api/2.0/dbfs/add-block"
        chunk_size = 1024 * 1024  # 1MB chunks
        
        with open(local_file_path, 'rb') as f:
            while True:
                chunk = f.read(chunk_size)
                if not chunk:
                    break
                
                add_block_payload = {
                    "handle": handle,
                    "data": base64.b64encode(chunk).decode('utf-8')
                }
                
                response = requests.post(add_block_url, headers=headers, json=add_block_payload, timeout=60)
                if response.status_code != 200:
                    print(f"❌ Failed to add block: {response.text[:200]}")
                    return False
        
        # Step 3: Close handle
        close_url = f"{config['base_url']}/api/2.0/dbfs/close"
        close_payload = {"handle": handle}
        
        response = requests.post(close_url, headers=headers, json=close_payload, timeout=30)
        if response.status_code != 200:
            print(f"⚠ Warning: Failed to close handle, but file may be uploaded")
        
        print(f"✓ Uploaded: {file_name} → {dbfs_path} ({file_size:,} bytes)")
        return True
        
    except Exception as e:
        print(f"❌ Error: {e}")
        return False


def main():
    """Main upload function - tries multiple methods"""
    import argparse
    
    parser = argparse.ArgumentParser(description="Upload CSV files to Unity Catalog Volume")
    parser.add_argument("--data-dir", default="data/raw", help="Directory with CSV files")
    parser.add_argument("--catalog", default="ad_demo_catalog", help="Catalog name")
    parser.add_argument("--schema", default="bronze", help="Schema name")
    parser.add_argument("--volume", default="raw_volume", help="Volume name")
    parser.add_argument("--subfolder", default="credit_card_payments", help="Subfolder")
    parser.add_argument("--method", choices=["workspace", "dbfs", "streaming", "auto"], 
                       default="auto", help="Upload method")
    
    args = parser.parse_args()
    
    print("=" * 60)
    print("Upload CSV Files to Unity Catalog Volume")
    print("=" * 60)
    
    try:
        config = get_databricks_config()
    except ValueError as e:
        print(f"❌ {e}")
        sys.exit(1)
    
    data_path = Path(args.data_dir)
    if not data_path.exists():
        print(f"❌ Data directory not found: {args.data_dir}")
        sys.exit(1)
    
    csv_files = list(data_path.glob("*.csv"))
    if not csv_files:
        print(f"❌ No CSV files found in {args.data_dir}")
        sys.exit(1)
    
    print(f"\nFound {len(csv_files)} CSV files to upload\n")
    
    success_count = 0
    failed_count = 0
    
    for csv_file in csv_files:
        file_name = csv_file.name
        volume_path = f"{args.catalog}/{args.schema}/{args.volume}/{args.subfolder}/{file_name}"
        
        print(f"Uploading {file_name}...")
        
        # Try different methods
        success = False
        if args.method == "workspace":
            success = upload_file_to_volume_workspace_api(str(csv_file), volume_path, config)
        elif args.method == "dbfs":
            success = upload_file_to_volume_dbfs_api(str(csv_file), volume_path, config)
        elif args.method == "streaming":
            success = upload_file_to_volume_streaming(str(csv_file), volume_path, config)
        else:  # auto - try methods in order
            # Try workspace API first
            success = upload_file_to_volume_workspace_api(str(csv_file), volume_path, config)
            if not success:
                # Fallback to DBFS API
                print(f"  Trying DBFS API...")
                success = upload_file_to_volume_dbfs_api(str(csv_file), volume_path, config)
            if not success:
                # Fallback to streaming
                print(f"  Trying streaming API...")
                success = upload_file_to_volume_streaming(str(csv_file), volume_path, config)
        
        if success:
            success_count += 1
        else:
            failed_count += 1
        print()
    
    print("=" * 60)
    print(f"Upload Summary:")
    print(f"  ✓ Successful: {success_count}")
    print(f"  ❌ Failed: {failed_count}")
    print("=" * 60)
    
    if success_count > 0:
        print(f"\n✓ Files uploaded to: /Volumes/{args.catalog}/{args.schema}/{args.volume}/{args.subfolder}/")
    
    sys.exit(0 if failed_count == 0 else 1)


if __name__ == "__main__":
    main()

