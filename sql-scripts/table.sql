-- This script checks if the 'customers' table exists and creates it if it does not.
-- If the table already exists, it will print a message indicating that.
IF NOT EXISTS (
    SELECT * FROM sys.tables WHERE name = 'customers'
)
BEGIN
    CREATE TABLE dbo.customers (
        customer_id INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(100) NOT NULL,
        email NVARCHAR(100) UNIQUE,
        phone NVARCHAR(15),
        created_at DATETIME DEFAULT GETDATE()
    );
    PRINT '✅ Table created.';
END
ELSE
BEGIN
    PRINT 'ℹ️ Table already exists.';
END
