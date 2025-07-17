param(
    [Parameter(Mandatory=$true)]
    [string]$SqlScriptsPath,

    [Parameter(Mandatory=$true)]
    [string]$SqlServerName,

    [Parameter(Mandatory=$true)]
    [string]$SqlDatabaseName,

    # Entra ID parameters
    [Parameter(Mandatory=$true)]
    [string]$TenantId,

    [Parameter(Mandatory=$true)]
    [string]$ClientId,

    [Parameter(Mandatory=$true)]
    [string]$ClientSecret
)

#region Helper Functions (if not already defined in a common module)

# Function to get an access token for Azure SQL using a Service Principal
function Get-AzureSqlAccessToken {
    param(
        [string]$TenantId,
        [string]$ClientId,
        [string]$ClientSecret
    )

    Write-Host "Acquiring access token for SQL Database..."

    # Resource URL for Azure SQL Database
    $resource = "https://database.windows.net/"

    # Construct the body for the OAuth token request
    $body = @{
        grant_type    = "client_credentials"
        client_id     = $ClientId
        client_secret = $ClientSecret
        resource      = $resource
    }

    $uri = "https://login.microsoftonline.com/$TenantId/oauth2/token"

    try {
        $response = Invoke-RestMethod -Method POST -Uri $uri -Body $body -ContentType "application/x-www-form-urlencoded"
        $accessToken = $response.access_token
        if (-not $accessToken) {
            throw "Failed to retrieve access token. Response: $($response | ConvertTo-Json)"
        }
        Write-Host "Access token acquired successfully."
        return $accessToken
    }
    catch {
        Write-Error "Error acquiring access token: $($_.Exception.Message)"
        throw $_.Exception
    }
}

#endregion

try {
    # Install SqlServer module if not present (Azure DevOps agents usually have it, but good practice)
    if (-not (Get-Module -ListAvailable -Name SqlServer)) {
        Write-Host "SqlServer module not found. Attempting to install..."
        Install-Module -Name SqlServer -Force -AllowClobber -Scope CurrentUser
        Write-Host "SqlServer module installed."
    } else {
        Write-Host "SqlServer module is already installed."
    }

    Import-Module SqlServer

    # Get the access token
    $accessToken = Get-AzureSqlAccessToken -TenantId $TenantId -ClientId $ClientId -ClientSecret $ClientSecret

    # Construct the connection string using the AccessToken
    # Note: For Entra ID authentication, you provide the AccessToken directly.
    # User ID and Password are NOT used here for Service Principal authentication.
    $connectionString = "Server=tcp:$SqlServerName,1433;Initial Catalog=$SqlDatabaseName;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"

    Write-Host "Attempting to connect to SQL Database: $SqlServerName, Database: $SqlDatabaseName using Entra ID authentication..."

    # Create a SqlConnection object
    $sqlConnection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
    $sqlConnection.AccessToken = $accessToken

    # Open the SQL connection
    $sqlConnection.Open()
    Write-Host "Successfully connected to SQL Database."

    # --- SQL Script Execution Logic ---
    # This is where you'd iterate through your SQL scripts and execute them.
    # Example (assuming your scripts are in .sql files in SqlScriptsPath):

    $sqlFiles = Get-ChildItem -Path $SqlScriptsPath -Filter "*.sql" | Sort-Object Name

    if ($sqlFiles.Count -eq 0) {
        Write-Host "No SQL script files found in '$SqlScriptsPath'."
    } else {
        foreach ($sqlFile in $sqlFiles) {
            Write-Host "Executing SQL script: $($sqlFile.Name)"
            $sqlScriptContent = Get-Content -Path $sqlFile.FullName -Raw

            $sqlCommand = New-Object System.Data.SqlClient.SqlCommand($sqlScriptContent, $sqlConnection)
            $rowsAffected = $sqlCommand.ExecuteNonQuery()
            Write-Host "Script $($sqlFile.Name) executed. Rows affected: $rowsAffected"
        }
    }

    Write-Host "All SQL scripts executed successfully."

}
catch {
    Write-Error "An error occurred: $($_.Exception.Message)"
    throw # Re-throw the exception to fail the pipeline task
}
finally {
    # Close the connection if it was opened
    if ($sqlConnection -and $sqlConnection.State -eq 'Open') {
        $sqlConnection.Close()
        Write-Host "SQL Connection closed."
    }
}
