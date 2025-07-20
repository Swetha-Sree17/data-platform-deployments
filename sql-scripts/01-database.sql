-- Set the database context to master, where sys.databases resides
USE master;
GO

-- Check if the database 'customerdata' exists
IF NOT EXISTS (
    SELECT name
    FROM sys.databases
    WHERE name = N'customerdata'
)
BEGIN
    -- If it doesn't exist, create the database
    CREATE DATABASE [customerdata];
    PRINT 'Database "customerdata" created successfully.';
END
ELSE
BEGIN
    -- If it already exists, print a message
    PRINT 'Database "customerdata" already exists.';
END
GO