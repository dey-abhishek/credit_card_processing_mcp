#!/bin/bash
# Upload CSV files to Unity Catalog Volume using Databricks CLI

# Load environment variables
source setup_env.sh

# Set Databricks CLI configuration
export DATABRICKS_HOST
export DATABRICKS_TOKEN

# Configure CLI (if not already configured)
# databricks configure --token <<EOF
# $DATABRICKS_HOST
# $DATABRICKS_TOKEN
# EOF

echo "Uploading CSV files to UC Volume..."
echo "Volume path: /Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/"

# Create directory first (if needed)
# databricks fs mkdirs /Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments

# Upload each CSV file
for file in data/raw/*.csv; do
    filename=$(basename "$file")
    echo "Uploading $filename..."
    databricks fs cp "$file" "/Volumes/ad_demo_catalog/bronze/raw_volume/credit_card_payments/$filename" --overwrite
    if [ $? -eq 0 ]; then
        echo "✓ Uploaded $filename"
    else
        echo "❌ Failed to upload $filename"
    fi
done

echo ""
echo "Upload complete!"

