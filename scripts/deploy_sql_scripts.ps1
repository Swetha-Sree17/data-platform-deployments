# --- Configuration (These will be passed as environment variables from the Azure DevOps pipeline) ---
$SQL_SERVER = $env:SQL_SERVER
$SQL_DATABASE = $env:SQL_DATABASE
$SQL_USERNAME = $env:SQL_USERNAME
$SQL_PASSWORD = $env:SQL_PASSWORD
# The path where SQL scripts are located, relative to the pipeline's checkout directory.
# This will be set by the YAML pipeline.
$SQL_SCRIPTS_PATH = $env:SQL_SCRIPTS_PATH

# --- Input Validation ---
if (-not ($SQL_SERVER -and $SQL_DATABASE -and $SQL_USERNAME -and $SQL_PASSWORD)) {
    Write-Error "Error: SQL server connection details (SQL_SERVER, SQL_DATABASE, SQL_USERNAME, SQL_PASSWORD) must be provided as environment variables."
    exit 1
}

Write-Host "Attempting to deploy SQL scripts to SQL Server: $SQL_SERVER, Database: $SQL_DATABASE"

# --- Find and Order SQL Scripts ---
# Ensure the SQL scripts path actually exists
if (-not (Test-Path -Path $SQL_SCRIPTS_PATH -PathType Container)) {
    Write-Error "Error: SQL scripts path '$SQL_SCRIPTS_PATH' does not exist or is not a directory."
    exit 1
}

# Find all .sql files in the specified directory and sort them by name.
# This relies on a consistent naming convention like '01-database.sql', '02-table.sql'.
$sql_files = Get-ChildItem -Path $SQL_SCRIPTS_PATH -Filter "*.sql" | Sort-Object Name

if (-not $sql_files) {
    Write-Host "No SQL scripts found in: $SQL_SCRIPTS_PATH"
    exit 0 # Exit successfully if no scripts are found
}

Write-Host "Found $($sql_files.Count) SQL scripts to execute in order:"
foreach ($file in $sql_files) {
    Write-Host "- $($file.Name)"
}

# --- Execute SQL Scripts using sqlcmd ---
foreach ($script_file in $sql_files) {
    $script_path = $script_file.FullName
    Write-Host "`n--- Executing script: $($script_file.Name) ---"

    try {
        # Construct the sqlcmd command
        # -S: Server name
        # -d: Database name
        # -U: Username
        # -P: Password
        # -i: Input file
        # -b: Exit batch on error
        # -r: Redirect error messages to stderr
        # -W: Remove trailing spaces from column data
        # -h -1: Do not print column headers (useful for cleaner output if not querying)
        # -V 16: Set severity level (optional, but good for error reporting)
        $sqlcmd_command = "sqlcmd -S $SQL_SERVER -d $SQL_DATABASE -U $SQL_USERNAME -P `"$SQL_PASSWORD`" -i `"$script_path`" -b -r -W"

        # Execute the sqlcmd command
        Invoke-Expression $sqlcmd_command

        # Check the exit code of the last executed command (sqlcmd)
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Error executing script $($script_file.Name). sqlcmd exited with code $LASTEXITCODE."
            exit 1 # Exit with error code
        }
        Write-Host "--- Successfully executed: $($script_file.Name) ---"
    } catch {
        Write-Error "An unexpected error occurred while processing $($script_file.Name): $($_.Exception.Message)"
        exit 1
    }
}

Write-Host "`nAll SQL scripts executed successfully."

