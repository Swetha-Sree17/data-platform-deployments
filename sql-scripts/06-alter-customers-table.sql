-- Ensure we are in the correct database context
USE [customerdata];
GO

-- This script alters the 'customers' table by adding a new column.
-- It first checks if the column already exists to prevent errors on re-execution.
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE Name = N'address' AND Object_ID = Object_ID(N'dbo.customers')
)
BEGIN
    -- Add a new column 'address' to the 'customers' table
    ALTER TABLE dbo.customers
    ADD address NVARCHAR(255); -- Adding a new column for customer's address, allowing NULLs initially

    PRINT '✅ Column "address" added to "customers" table.';
END
ELSE
BEGIN
    PRINT 'ℹ️ Column "address" already exists in "customers" table.';
END
GO

-- You can also add other types of alterations, for example:
-- To add a column with a default value:
-- IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE Name = N'is_active' AND Object_ID = Object_ID(N'dbo.customers'))
-- BEGIN
--     ALTER TABLE dbo.customers
--     ADD is_active BIT DEFAULT 1;
--     PRINT '✅ Column "is_active" added to "customers" table.';
-- END
-- GO

-- To modify an existing column (e.g., increase length, change NULLability):
-- ALTER TABLE dbo.customers
-- ALTER COLUMN phone NVARCHAR(20) NOT NULL; -- Example: Change phone to NOT NULL and increase length
-- PRINT '✅ Column "phone" modified in "customers" table.';
-- GO

-- To drop a column:
-- IF EXISTS (SELECT 1 FROM sys.columns WHERE Name = N'old_column' AND Object_ID = Object_ID(N'dbo.customers'))
-- BEGIN
--     ALTER TABLE dbo.customers
--     DROP COLUMN old_column;
--     PRINT '✅ Column "old_column" dropped from "customers" table.';
-- END
-- GO

-- Verify the table structure after alteration
SELECT C.name AS ColumnName, T.name AS DataType, C.max_length, C.is_nullable
FROM sys.columns C
JOIN sys.types T ON C.system_type_id = T.system_type_id
WHERE C.object_id = OBJECT_ID('dbo.customers');
GO
