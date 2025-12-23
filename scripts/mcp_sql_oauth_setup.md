# MCP Databricks SQL OAuth Setup Guide

This guide covers setting up OAuth authentication for the Databricks MCP SQL server.

## Your MCP SQL Server URL

**URL**: `https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql`

## Required OAuth Scopes

According to the [Databricks MCP documentation](https://docs.databricks.com/aws/en/generative-ai/mcp/connect-external-services#configure-oauth-scopes), MCP Databricks SQL requires the following scopes:

| Scope | Description |
|-------|-------------|
| `mcp.sql` | Access to MCP SQL server functionality |
| `sql.warehouses` | Access to SQL warehouse information |
| `sql.statement-execution` | Execute SQL statements |

**Alternative**: You can use `all-apis` scope which grants access to all Databricks APIs (simpler but less granular).

## Step 1: Create OAuth Application in Databricks

### Using Account Console (UI)

1. Log in to Databricks Account Console (not workspace)
2. Go to **Settings** → **App Connections**
3. Click **Add connection**
4. Configure the application:
   - **Name**: `dbt-mcp-sql-client` (or your preferred name)
   - **Redirect URLs**: 
     - For local development: `http://localhost:6274/oauth/callback`
     - For web clients: Check your client's documentation
   - **Client type**: 
     - **Public**: Uncheck "Generate a client secret" (simpler, for browser-based clients)
     - **Confidential**: Keep checked (for server-side applications with client secret)
   - **Scopes**: 
     - Either select: `mcp.sql`, `sql.warehouses`, `sql.statement-execution`
     - OR select: `all-apis` (broader access)
   - **Token expiration**: 
     - Access token TTL: 60 minutes (default)
     - Refresh token TTL: 10080 minutes (7 days, default)
5. Click **Save**
6. **Copy the Client ID** (and Client Secret if using confidential client)

### Using Databricks CLI

```bash
databricks account custom-app-integration create --json '{
  "name": "dbt-mcp-sql-client",
  "redirect_urls": ["http://localhost:6274/oauth/callback"],
  "confidential": false,
  "scopes": ["mcp.sql", "sql.warehouses", "sql.statement-execution"],
  "token_access_policy": {
    "access_token_ttl_in_minutes": 60,
    "refresh_token_ttl_in_minutes": 10080
  }
}'
```

Or with `all-apis` scope:
```bash
databricks account custom-app-integration create --json '{
  "name": "dbt-mcp-sql-client",
  "redirect_urls": ["http://localhost:6274/oauth/callback"],
  "confidential": false,
  "scopes": ["all-apis"],
  "token_access_policy": {
    "access_token_ttl_in_minutes": 60,
    "refresh_token_ttl_in_minutes": 10080
  }
}'
```

## Step 2: Configure Network Access (if needed)

If your Databricks workspace has IP access restrictions:

1. Get your client's outbound IP addresses
2. Add them to the workspace allowlist
3. Go to **Workspace Settings** → **IP Access Lists**
4. Add your IPs to the allowlist

## Step 3: Use OAuth with MCP Clients

### For Cursor IDE

If using Cursor with MCP support:

1. Locate your MCP config: `~/.cursor/mcp.json`
2. Add configuration:

**For Public OAuth Client** (no secret):
```json
{
  "mcpServers": {
    "databricks-mcp-sql": {
      "type": "streamable-http",
      "url": "https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql",
      "headers": {
        "Authorization": "Bearer <OAUTH_ACCESS_TOKEN>"
      },
      "note": "Databricks MCP SQL Server"
    }
  }
}
```

**Using mcp-remote** (for OAuth flow):
```json
{
  "mcpServers": {
    "databricks-mcp-sql": {
      "command": "npx",
      "args": [
        "mcp-remote",
        "https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql",
        "--static-oauth-client-info",
        "{ \"client_id\": \"$DATABRICKS_OAUTH_CLIENT_ID\" }"
      ]
    }
  }
}
```

Then set environment variable:
```bash
export DATABRICKS_OAUTH_CLIENT_ID="your-client-id-here"
```

### For Claude Desktop

1. Locate config: 
   - macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`
   - Windows: `%APPDATA%\Claude\claude_desktop_config.json`

2. Add configuration:
```json
{
  "mcpServers": {
    "databricks-mcp-sql": {
      "command": "npx",
      "args": [
        "mcp-remote",
        "https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql",
        "--static-oauth-client-info",
        "{ \"client_id\": \"$DATABRICKS_OAUTH_CLIENT_ID\" }"
      ]
    }
  }
}
```

3. Set environment variable and restart Claude Desktop

### For MCP Inspector (Testing Tool)

1. Run: `npx @modelcontextprotocol/inspector`
2. Set **Transport Type**: `Streamable HTTP`
3. Enter URL: `https://e2-demo-field-eng.cloud.databricks.com/api/2.0/mcp/sql`
4. In **Authentication** section:
   - Add OAuth Client ID
   - Click **Open Auth Settings**
   - Choose **Guided** or **Quick** flow
   - Complete OAuth flow
   - Copy the access token
5. Paste token in **Bearer Token** under **API Token Authentication**
6. Click **Connect**

## Step 4: Using OAuth Token with dbt

For dbt, PAT (Personal Access Token) is typically simpler than OAuth. However, if you want to use OAuth:

1. Complete OAuth flow to get access token
2. Use the access token as `DATABRICKS_TOKEN`:

```bash
export DATABRICKS_TOKEN="oauth-access-token-here"
```

**Note**: OAuth access tokens expire (typically 60 minutes), so you'll need to refresh periodically or use the refresh token.

## OAuth vs PAT Comparison

| Feature | OAuth | PAT |
|---------|-------|-----|
| Security | High - scoped permissions | Medium - token-based |
| Token Refresh | Automatic with refresh token | Manual regeneration |
| Best For | Production, teams | Development, testing |
| Setup Complexity | More complex | Simpler |
| MCP SQL Support | ✅ Yes | ✅ Yes |
| dbt Integration | Works but more complex | Recommended |

## Troubleshooting

### OAuth Flow Fails
- Verify redirect URLs match exactly
- Check client ID is correct
- Ensure scopes include `mcp.sql`, `sql.warehouses`, `sql.statement-execution`
- Check network access if IP restrictions exist

### Token Expired
- OAuth access tokens expire (default: 60 minutes)
- Use refresh token to get new access token
- Or re-run OAuth flow

### Scope Errors
- Verify OAuth application has correct scopes
- Check you selected: `mcp.sql`, `sql.warehouses`, `sql.statement-execution`
- Or use `all-apis` scope

## References

- [Databricks MCP OAuth Scopes](https://docs.databricks.com/aws/en/generative-ai/mcp/connect-external-services#configure-oauth-scopes)
- [Databricks MCP Connection Guide](https://docs.databricks.com/aws/en/generative-ai/mcp/connect-external-services)
- [MCP Protocol Specification](https://modelcontextprotocol.io/)

