-- This script checks if the 'sales' table exists and creates it if it does not.
-- If the table already exists, it will print a message indicating that.
IF NOT EXISTS (
    SELECT * FROM sys.tables WHERE name = 'sales'
)
BEGIN
    CREATE TABLE dbo.sales (
        sale_id INT IDENTITY(1,1) PRIMARY KEY,
        customer_id INT, -- Foreign key referencing the customers table
        product_name NVARCHAR(255) NOT NULL,
        quantity INT NOT NULL,
        price DECIMAL(10, 2) NOT NULL,
        sale_date DATETIME DEFAULT GETDATE(),
        -- Optional: Add a foreign key constraint if the 'customers' table exists
        -- FOREIGN KEY (customer_id) REFERENCES dbo.customer(customer_id)
    );
    PRINT '✅ Table ''sales'' created successfully.';
END
ELSE
BEGIN
    PRINT 'ℹ️ Table ''sales'' already exists.';
END
