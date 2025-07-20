-- Ensure we are in the correct database context before inserting data
USE [customerdata];
GO

-- Insert sample data into the 'customers' table
-- The customer_id is an IDENTITY column, so it will be automatically generated.
INSERT INTO dbo.customers (name, email, phone)
VALUES
    ('Alice Smith', 'alice.smith@example.com', '555-123-4567'),
    ('Bob Johnson', 'bob.johnson@example.com', '555-987-6543'),
    ('Charlie Brown', 'charlie.brown@example.com', NULL), -- Phone is optional
    ('Diana Prince', 'diana.prince@example.com', '555-111-2222');
GO

-- You can also insert one row at a time:
-- INSERT INTO dbo.customers (name, email, phone)
-- VALUES ('Eve Adams', 'eve.adams@example.com', '555-333-4444');
-- GO

-- Verify the inserted data
SELECT customer_id, name, email, phone, created_at
FROM dbo.customers;
GO
