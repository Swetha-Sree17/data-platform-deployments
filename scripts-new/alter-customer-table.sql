-- This script checks if the 'customer' table exists and creates it if it does not.
-- If the table already exists, it will check for and add a 'last_login_at' column if it doesn't exist.
IF NOT EXISTS (
    SELECT * FROM sys.tables WHERE name = 'customer' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    -- Create the table with all initial columns, including 'last_login_at'
    CREATE TABLE dbo.customer (
        customer_id INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(100) NOT NULL,
        email NVARCHAR(100) UNIQUE,
        phone NVARCHAR(15),
        created_at DATETIME DEFAULT GETDATE(),
        last_login_at DATETIME -- New column added during initial creation
    );
    PRINT '✅ Table dbo.customer created with last_login_at column.';
END
ELSE
BEGIN
    PRINT 'ℹ️ Table dbo.customer already exists.';

    -- Check if the 'last_login_at' column exists in the existing table
    IF NOT EXISTS (
        SELECT * FROM sys.columns
        WHERE object_id = OBJECT_ID('dbo.customer') AND name = 'last_login_at'
    )
    BEGIN
        -- Add the 'last_login_at' column if it does not exist
        ALTER TABLE dbo.customer
        ADD last_login_at DATETIME;
        PRINT '✅ Column last_login_at added to dbo.customer.';
    END
    ELSE
    BEGIN
        PRINT 'ℹ️ Column last_login_at already exists in dbo.customer.';
    END
END
