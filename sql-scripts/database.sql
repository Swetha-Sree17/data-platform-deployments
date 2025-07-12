-- This script checks if a database exists and creates it if it does not.
-- If the database already exists, it will print a message indicating that.
IF NOT EXISTS (
    SELECT name 
    FROM sys.databases 
    WHERE name = N'customerdata'
)
BEGIN
    CREATE DATABASE [customerdata];
    PRINT 'Database created.';
END
ELSE
BEGIN
    PRINT 'Database already exists.';
END
