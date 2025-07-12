IF NOT EXISTS (
    SELECT * 
    FROM INFORMATION_SCHEMA.TABLES 
    WHERE TABLE_NAME = 'customerdatatable'
      AND TABLE_SCHEMA = 'dbo'  -- Adjust schema if needed/dbo is database default schema
)
BEGIN
    CREATE TABLE dbo.customertable (
        Id INT PRIMARY KEY,
        Name NVARCHAR(100),
        CreatedDate DATETIME DEFAULT GETDATE()
    );
    PRINT 'Table created.';
END
ELSE
BEGIN
    PRINT 'Table already exists.';
END
