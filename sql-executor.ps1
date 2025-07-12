<#
.SYNOPSIS
    Executes SQL scripts against an Azure SQL Database in a specified order.

.DESCRIPTION
    This script is designed to be run within an Azure DevOps pipeline using the Azure CLI task.
    It finds all .sql files in a given directory, sorts them alphabetically (which handles
    naming conventions like 01-script.sql, 02-script.sql), and executes each one
    against the specified Azure SQL Server database using sqlcmd.exe.

.PARAMETER SqlScriptsPath
    The path to the directory containing your SQL scripts. This path is relative
    to the pipeline's working directory after the repository has been cloned.

.PARAMETER SqlServerName
    The fully qualified name of your Azure SQL Server (e.g., yourserver.database.windows.net).

.PARAMETER SqlDatabaseName
    The name of the database on the Azure SQL Server to connect to.

.PARAMETER SqlAdminLogin
    The username for connecting to the Azure SQL Server.

.PARAMETER SqlAdminPassword
    The password for the SQL Server login. It is highly recommended to pass this
    as a secret variable in your Azure DevOps pipeline.

.EXAMPLE
    # Example usage in an Azure DevOps pipeline (see azure-pipelines.yml below)
    # This script is typically run via the AzureCLI@2 task.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$SqlScriptsPath,

    [Parameter(Mandatory=$true)]
    [string]$SqlServerName,

    [Parameter(Mandatory=$true)]
    [string]$SqlDatabaseName,

    [Parameter(Mandatory=$true)]
    [string]$SqlAdminLogin,

    [Parameter(Mandatory=$true)]
    [string]$SqlAdminPassword
)

Write-Host "Starting SQL script execution..."
Write-Host "SQL Scripts Path: $SqlScriptsPath"
Write-Host "SQL Server: $SqlServerName"
Write-Host "SQL Database: $SqlDatabaseName"
Write-Host "SQL Admin Login: $SqlAdminLogin"

# Check if the SQL scripts directory exists
if (-not (Test-Path -Path $SqlScriptsPath -PathType Container)) {
    Write-Error "Error: The specified SQL scripts path '$SqlScriptsPath' does not exist."
    exit 1
}

# Find all .sql files and sort them alphabetically
# This ensures scripts like 01-database.sql run before 02-table.sql
$sqlFiles = Get-ChildItem -Path $SqlScriptsPath -Filter "*.sql" | Sort-Object Name

if ($sqlFiles.Count -eq 0) {
    Write-Warning "No SQL scripts found in '$SqlScriptsPath'. Exiting."
    exit 0
}

Write-Host "Found $($sqlFiles.Count) SQL scripts to execute:"
$sqlFiles | ForEach-Object { Write-Host "- $($_.Name)" }

# Loop through each SQL file and execute it
foreach ($file in $sqlFiles) {
    $scriptPath = $file.FullName
    Write-Host "Executing script: $($file.Name)..."

    # Construct the sqlcmd command
    # -S: Server name (tcp: is good practice for Azure SQL)
    # -d: Database name
    # -U: Username
    # -P: Password
    # -i: Input file (the SQL script)
    # -b: Exit batch on error (important for pipeline failure)
    # -r -1: Redirect error messages to stderr (useful for pipeline logs)
    # -W: Remove trailing spaces from output
    $command = "sqlcmd.exe -S `"$SqlServerName`" -d `"$SqlDatabaseName`" -U `"$SqlAdminLogin`" -P `"$SqlAdminPassword`" -i `"$scriptPath`" -b -r -1 -W"

    # Execute the command
    $process = Start-Process -FilePath "sqlcmd.exe" -ArgumentList "-S `"$SqlServerName`" -d `"$SqlDatabaseName`" -U `"$SqlAdminLogin`" -P `"$SqlAdminPassword`" -i `"$scriptPath`" -b -r -1 -W" -NoNewWindow -Wait -PassThru -ErrorAction Stop

    # Check the exit code of sqlcmd.exe
    if ($process.ExitCode -ne 0) {
        Write-Error "Error: SQL script $($file.Name) failed with exit code $($process.ExitCode)."
        exit $process.ExitCode # Exit the PowerShell script with the same error code
    } else {
        Write-Host "Successfully executed script: $($file.Name)"
    }
}

Write-Host "All SQL scripts executed successfully."
