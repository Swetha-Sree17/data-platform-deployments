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





What is use of # Function to get an access token for Azure SQL using a Service Principal and # get the access token. Is both are same? do we need to use both in above script

No, # Function to get an access token for Azure SQL using a Service Principal and # Get the access token are not the same thing, but they are related and both are necessary in the provided script. Let me explain:

# Function to get an access token for Azure SQL using a Service Principal:

This is a comment describing a function definition.

The actual function is named Get-AzureSqlAccessToken.

Purpose of the function: This block of code (function Get-AzureSqlAccessToken { ... }) defines a reusable piece of logic. Its sole purpose is to encapsulate the steps required to communicate with Microsoft Entra ID and request an access token for accessing Azure SQL Database. It takes TenantId, ClientId, and ClientSecret as inputs and returns the access token.

Why a function?:

Reusability: If you needed to get an access token multiple times within the script (though not common for SQL connections in one script), you could call this function repeatedly.

Modularity/Readability: It makes the script more organized and easier to understand. The complex logic of token acquisition is isolated within this function.

Error Handling: Errors specific to token acquisition can be handled within the function.

# Get the access token:

This is a comment describing an action or a step in the main execution flow of the script.

The actual line of code associated with this comment is:

PowerShell

$accessToken = Get-AzureSqlAccessToken -TenantId $TenantId -ClientId $ClientId -ClientSecret $ClientSecret
Purpose of this line: This line of code is where the previously defined function Get-AzureSqlAccessToken is actually called (or invoked). It passes the necessary parameters (TenantId, ClientId, ClientSecret) to the function, and the function's return value (the access token) is then stored in the $accessToken variable.

Do we need to use both in the above script?

Yes, you absolutely need both.

You need the function definition (# Function to get an access token...) because it provides the blueprint or the instructions on how to get an access token. Without this definition, PowerShell wouldn't know what Get-AzureSqlAccessToken means.

You need the function call (# Get the access token...) because that's when you actually execute the instructions defined in the function to obtain the token at runtime. Without this call, the $accessToken variable would never be populated, and your SQL connection using Entra ID authentication would fail because it wouldn't have a token.

Think of it like this:

The function definition is like writing a recipe in a cookbook. It tells you how to bake a cake.

The function call is like deciding to actually bake the cake by following that specific recipe from the cookbook.

You need both the recipe and the act of baking to get a cake!
