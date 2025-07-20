-- Ensure we are in the correct database context before inserting data
USE [customerdata];
GO

-- Insert sample data into the 'sales' table
-- The sale_id is an IDENTITY column, so it will be automatically generated.
-- We are linking sales to existing customer_ids from the 'customers' table.
INSERT INTO dbo.sales (customer_id, amount)
VALUES
    (1, 150.75),  -- Sale for Alice Smith (assuming customer_id 1)
    (2, 200.00),  -- Sale for Bob Johnson (assuming customer_id 2)
    (1, 50.20),   -- Another sale for Alice Smith
    (3, 300.50),  -- Sale for Charlie Brown (assuming customer_id 3)
    (4, 75.00),   -- Sale for Diana Prince (assuming customer_id 4)
    (2, 120.99);  -- Another sale for Bob Johnson
GO

-- Verify the inserted data
SELECT sale_id, customer_id, sale_date, amount
FROM dbo.sales;
GO
