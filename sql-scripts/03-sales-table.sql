-- Ensure we are in the correct database context
USE [customerdata];
GO

-- This script checks if the 'sales' table exists and creates it if it does not.
-- If the table already exists, it will print a message indicating that.
IF NOT EXISTS (
    SELECT *
    FROM sys.tables
    WHERE name = 'sales'
)
BEGIN
    -- Create the 'sales' table
    CREATE TABLE dbo.sales (
        sale_id INT IDENTITY(1,1) PRIMARY KEY, -- Unique identifier for each sale, auto-increments
        customer_id INT NOT NULL,              -- Foreign key referencing the customers table
        sale_date DATETIME DEFAULT GETDATE(),  -- Timestamp of the sale, defaults to current date/time
        amount DECIMAL(10, 2) NOT NULL,        -- Total amount of the sale, with 2 decimal places
        
        -- Add a foreign key constraint to link with the customers table
        CONSTRAINT FK_Sales_Customers FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id)
    );
    PRINT '✅ Table "sales" created successfully in "customerdata" database.';
END
ELSE
BEGIN
    PRINT 'ℹ️ Table "sales" already exists in "customerdata" database.';
END
GO
