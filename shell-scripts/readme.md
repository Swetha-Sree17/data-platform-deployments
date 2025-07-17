Azure DevOps Pipeline Configuration (Example using PowerShell@2 task):

In your Azure DevOps pipeline YAML file:

steps:
- task: PowerShell@2
  displayName: 'Execute SQL Scripts with Entra ID Auth'
  inputs:
    targetType: 'filePath'
    filePath: 'path/to/your/sql-script-entra-id.ps1' # Adjust this path
    arguments: |
      -SqlScriptsPath "$(sqlScriptsRelativePath)" `
      -SqlServerName "$(sqlServerName)" `
      -SqlDatabaseName "$(sqlDatabaseName)" `
      -TenantId "$(azureTenantId)" `
      -ClientId "$(azureClientId)" `
      -ClientSecret "$(azureClientSecret)"
    pwsh: true # Use PowerShell Core (pwsh) for cross-platform compatibility

  Before Running:

Register an Application in Microsoft Entra ID:

Go to Azure Portal -> Microsoft Entra ID -> App registrations.

Click "New registration".

Give it a name (e.g., AzureDevOpsSqlExecutor).

Select "Accounts in this organizational directory only (Default Directory only - Single tenant)".

(Optional) Set a Redirect URI if needed for interactive flows, but for client credentials, it's not strictly necessary.

Click "Register".

Record the Application (client) ID (this is your azureClientId) and Directory (tenant) ID (this is your azureTenantId) from the Overview page.

Create a Client Secret for the Application:

In the App Registration, go to "Certificates & secrets" -> "Client secrets" tab.

Click "New client secret".

Give it a description and set an expiration.

Immediately copy the Value of the secret after it's created. This is your azureClientSecret. You cannot retrieve it later.

Grant Permissions to the Service Principal in Azure SQL Database:

Set an Entra ID admin on your Azure SQL Server: If you haven't already, you need to set a Microsoft Entra admin for your Azure SQL Server. This can be a user or a group. This admin will be able to manage database users and roles using Entra ID.

Create a contained database user for your Service Principal: Connect to your Azure SQL Database using a tool that supports Entra ID authentication (like Azure Data Studio or SSMS with an Entra ID admin account). Then run the following SQL command in the specific database you want to access:

SQL

CREATE USER [YourServicePrincipalAppName] FROM EXTERNAL PROVIDER;
ALTER ROLE db_datareader ADD MEMBER [YourServicePrincipalAppName]; -- Example: Grant read access
ALTER ROLE db_datawriter ADD MEMBER [YourServicePrincipalAppName]; -- Example: Grant write access
-- Grant other roles as needed, e.g., db_owner for full control (use with caution!)
Replace YourServicePrincipalAppName with the display name of your registered application (Service Principal).

Set Azure DevOps Pipeline Variables:

In your Azure DevOps pipeline, go to Variables.

Add sqlScriptsRelativePath, sqlServerName, sqlDatabaseName.

Add azureTenantId with the Tenant ID you recorded.

Add azureClientId with the Client ID you recorded.

Add azureClientSecret with the Client Secret you recorded, and make sure to mark it as secret by clicking the lock icon.
