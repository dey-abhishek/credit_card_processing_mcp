"""
Script to upload CSV files to Databricks Unity Catalog Volumes
This script uploads the generated mock data CSV files to a UC Volume
"""

import os
import sys
from pathlib import Path
import requests
from typing import List, Optional

# Add project root to path
project_root = Path(__file__).parent.parent
sys.path.insert(0, str(project_root))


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


def upload_file_to_volume(
    local_file_path: str,
    volume_path: str,
    config: dict,
    overwrite: bool = True
) -> bool:
    """
    Upload a file to Unity Catalog Volume using Databricks Files API
    
    Args:
        local_file_path: Path to local file
        volume_path: Destination path in UC Volume (e.g., "ad_demo_catalog/bronze/raw_volume/credit_card_payments/transactions.csv")
        config: Databricks configuration dict
        overwrite: Whether to overwrite existing files
    
    Returns:
        True if successful, False otherwise
    """
    headers = {
        "Authorization": f"Bearer {config['token']}"
    }
    
    # Read file content
    if not os.path.exists(local_file_path):
        print(f"❌ File not found: {local_file_path}")
        return False
    
    file_size = os.path.getsize(local_file_path)
    
    # For Unity Catalog Volumes, use the Files API
    # API endpoint: /api/2.0/fs/files/{path}
    # Path format should be: catalog/schema/volume_name/path/to/file
    upload_url = f"{config['base_url']}/api/2.0/fs/files/{volume_path}"
    
    # Read file content
    with open(local_file_path, 'rb') as f:
        file_content = f.read()
    
    # For volumes, we use PUT method with Content-Type
    headers["Content-Type"] = "application/octet-stream"
    
    try:
        # Use PUT method to upload file
        response = requests.put(
            upload_url,
            headers=headers,
            data=file_content,
            params={"overwrite": "true" if overwrite else "false"}
        )
        
        if response.status_code in [200, 201]:
            print(f"✓ Uploaded: {os.path.basename(local_file_path)} → {volume_path} ({file_size:,} bytes)")
            return True
        elif response.status_code == 401:
            print(f"❌ Authentication failed. Check your token.")
            return False
        elif response.status_code == 404:
            print(f"❌ Volume path not found: {volume_path}")
            print(f"   Make sure the volume exists and path is correct")
            return False
        else:
            print(f"❌ Upload failed ({response.status_code}): {response.text[:300]}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Error uploading {os.path.basename(local_file_path)}: {e}")
        return False


def upload_csv_files_to_volume(
    data_dir: str,
    catalog: str = "ad_demo_catalog",
    schema: str = "bronze",
    volume_name: str = "raw_volume",
    subfolder: str = "credit_card_payments"
):
    """
    Upload all CSV files from data_dir to Unity Catalog Volume
    
    Args:
        data_dir: Local directory containing CSV files
        catalog: Unity Catalog catalog name (default: "main")
        schema: Unity Catalog schema name (default: "default")
        volume_name: Name of the Unity Catalog Volume
        subfolder: Subfolder within the volume to store files
    """
    print("=" * 60)
    print("Upload CSV Files to Unity Catalog Volume")
    print("=" * 60)
    
    # Get configuration
    try:
        config = get_databricks_config()
    except ValueError as e:
        print(f"❌ {e}")
        return
    
    print(f"\nConfiguration:")
    print(f"  Host: {config['host']}")
    print(f"  Catalog: {catalog}")
    print(f"  Schema: {schema}")
    print(f"  Volume: {volume_name}")
    print(f"  Destination: {catalog}/{schema}/{volume_name}/{subfolder}/")
    print()
    
    # Check data directory
    data_path = Path(data_dir)
    if not data_path.exists():
        print(f"❌ Data directory not found: {data_dir}")
        print(f"\nPlease generate mock data first:")
        print(f"  python scripts/generate_mock_data.py")
        return
    
    # Find all CSV files
    csv_files = list(data_path.glob("*.csv"))
    
    if not csv_files:
        print(f"❌ No CSV files found in {data_dir}")
        print(f"\nPlease generate mock data first:")
        print(f"  python scripts/generate_mock_data.py")
        return
    
    print(f"Found {len(csv_files)} CSV files to upload\n")
    
    # Upload each file
    success_count = 0
    failed_count = 0
    
    for csv_file in csv_files:
        file_name = csv_file.name
        volume_path = f"{catalog}/{schema}/{volume_name}/{subfolder}/{file_name}"
        
        if upload_file_to_volume(str(csv_file), volume_path, config):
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
        print(f"\n✓ Files uploaded to Unity Catalog Volume:")
        print(f"  Volume: {catalog}.{schema}.{volume_name}")
        print(f"  Path: {subfolder}/")
        print(f"\nTo access files in SQL:")
        print(f"  SELECT * FROM '{catalog}.{schema}.{volume_name}/{subfolder}/transactions.csv'")
        print(f"\nOr use COPY INTO:")
        print(f"  COPY INTO raw.transactions")
        print(f"  FROM '{catalog}.{schema}.{volume_name}/{subfolder}/transactions.csv'")
        print(f"  FILEFORMAT = CSV")
        print(f"  FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true');")


def create_volume_sql(catalog: str = "ad_demo_catalog", schema: str = "bronze", volume_name: str = "raw_volume"):
    """
    Generate SQL to create Unity Catalog Volume (if it doesn't exist)
    """
    return f"""
-- Create Unity Catalog Volume for raw data
-- Run this in Databricks SQL Editor

CREATE VOLUME IF NOT EXISTS {catalog}.{schema}.{volume_name}
COMMENT 'Volume for storing raw CSV data files';
"""


def main():
    """Main function"""
    import argparse
    
    parser = argparse.ArgumentParser(description="Upload CSV files to Unity Catalog Volume")
    parser.add_argument(
        "--data-dir",
        default="data/raw",
        help="Directory containing CSV files (default: data/raw)"
    )
    parser.add_argument(
        "--catalog",
        default="ad_demo_catalog",
        help="Unity Catalog catalog name (default: ad_demo_catalog)"
    )
    parser.add_argument(
        "--schema",
        default="bronze",
        help="Unity Catalog schema name (default: bronze)"
    )
    parser.add_argument(
        "--volume",
        default="raw_volume",
        help="Unity Catalog Volume name (default: raw_volume)"
    )
    parser.add_argument(
        "--subfolder",
        default="credit_card_payments",
        help="Subfolder within volume (default: credit_card_payments)"
    )
    parser.add_argument(
        "--create-volume-sql",
        action="store_true",
        help="Print SQL to create the volume"
    )
    
    args = parser.parse_args()
    
    if args.create_volume_sql:
        print(create_volume_sql(args.catalog, args.schema, args.volume))
        return
    
    upload_csv_files_to_volume(
        args.data_dir,
        args.catalog,
        args.schema,
        args.volume,
        args.subfolder
    )


if __name__ == "__main__":
    main()

