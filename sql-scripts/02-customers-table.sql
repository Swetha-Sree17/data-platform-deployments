-- Ensure we are in the correct database context
USE [customerdata];
GO

-- This script checks if the 'customers' table exists and creates it if it does not.
-- If the table already exists, it will print a message indicating that.
IF NOT EXISTS (
    SELECT *
    FROM sys.tables
    WHERE name = 'customers' -- Corrected to 'customers' for consistency
)
BEGIN
    -- Create the 'customers' table
    CREATE TABLE dbo.customers ( -- Corrected to 'customers' for consistency
        customer_id INT IDENTITY(1,1) PRIMARY KEY, -- Unique identifier for each customer, auto-increments
        name NVARCHAR(100) NOT NULL,              -- Customer's full name, cannot be NULL
        email NVARCHAR(100) UNIQUE,                -- Customer's email, must be unique (can be NULL if not provided)
        phone NVARCHAR(15),                        -- Customer's phone number (optional)
        created_at DATETIME DEFAULT GETDATE()      -- Timestamp when the record was created, defaults to current date/time
    );
    PRINT '✅ Table "customers" created successfully in "customerdata" database.';
END
ELSE
BEGIN
    PRINT 'ℹ️ Table "customers" already exists in "customerdata" database.';
END
GO
