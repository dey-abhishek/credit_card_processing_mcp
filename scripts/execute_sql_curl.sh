#!/bin/bash
# Execute SQL file using Databricks SQL Statement Execution API via curl

SQL_FILE="$1"
DESCRIPTION="${2:-Executing SQL}"

if [ -z "$SQL_FILE" ]; then
    echo "Usage: $0 <sql_file> [description]"
    exit 1
fi

if [ ! -f "$SQL_FILE" ]; then
    echo "Error: SQL file not found: $SQL_FILE"
    exit 1
fi

# Load environment
source setup_env.sh 2>/dev/null || {
    export DATABRICKS_HOST="e2-demo-field-eng.cloud.databricks.com"
    export DATABRICKS_HTTP_PATH="/sql/1.0/warehouses/91d4afc22b34a3bd"
    export DATABRICKS_TOKEN="xxxxxxxxxxxxxxxxx"
}

echo "============================================"
echo "$DESCRIPTION"
echo "============================================"

# Extract warehouse ID from HTTP path
WAREHOUSE_ID=$(echo "$DATABRICKS_HTTP_PATH" | awk -F'/' '{print $NF}')

# Read and split SQL statements
IFS=';' read -r -d '' -a statements < "$SQL_FILE"

count=1
total=${#statements[@]}

for statement in "${statements[@]}"; do
    # Trim whitespace
    stmt=$(echo "$statement" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    
    # Skip empty statements
    if [ -z "$stmt" ]; then
        continue
    fi
    
    echo ""
    echo "[$count/$total] Executing statement..."
    
    # Escape the SQL for JSON
    escaped_sql=$(echo "$stmt" | python3 -c "import sys, json; print(json.dumps(sys.stdin.read()))")
    
    # Create JSON payload
    json_payload="{\"statement\": $escaped_sql, \"warehouse_id\": \"$WAREHOUSE_ID\", \"wait_timeout\": \"30s\"}"
    
    # Execute SQL statement
    response=$(curl -s -X POST "https://$DATABRICKS_HOST/api/2.0/sql/statements" \
        -H "Authorization: Bearer $DATABRICKS_TOKEN" \
        -H "Content-Type: application/json" \
        -d "$json_payload")
    
    # Check for errors
    if echo "$response" | grep -q '"error_code"'; then
        echo "❌ Failed:"
        echo "$response" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('message', data))"
    else
        echo "✓ Success"
    fi
    
    count=$((count + 1))
done

echo ""
echo "============================================"
echo "Execution complete"
echo "============================================"

