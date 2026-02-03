-- ============================================
-- Script to Export Data as INSERT Statements
-- Run this in SQL Server Management Studio (SSMS)
-- ============================================

-- Instructions:
-- 1. Open SSMS and connect to your SQL Server
-- 2. Select your database (SalesSystem3)
-- 3. For each table, run the appropriate section below
-- 4. Copy the results and save to a new file: database/06_sample_data.sql

USE SalesSystem3;
GO

-- NOTE: This script provides a template for generating INSERT statements
-- You'll need to run this for each table in your database

-- Method 1: Using SSMS Built-in Feature (RECOMMENDED)
-- 1. Right-click on your database in Object Explorer
-- 2. Select Tasks > Generate Scripts
-- 3. Click Next, select "Select specific database objects"
-- 4. Check "Tables" and select all tables
-- 5. Click Next, then "Advanced"
-- 6. Set "Types of data to script" to "Data only" or "Schema and data"
-- 7. Set "Script for Server Version" to match your target server
-- 8. Click OK, then Next, and finish the wizard

-- Method 2: Manual INSERT generation for a specific table
-- Replace 'YourTableName' with your actual table name
-- Run this for each table you want to export data from

DECLARE @TableName NVARCHAR(128) = 'YourTableName'; -- CHANGE THIS

DECLARE @SQL NVARCHAR(MAX) = '';

SELECT @SQL = @SQL + 
    'INSERT INTO [' + @TableName + '] VALUES (' +
    STUFF((
        SELECT ',' + 
            CASE 
                WHEN DATA_TYPE IN ('varchar', 'char', 'nvarchar', 'nchar', 'text', 'ntext', 'datetime', 'date', 'time')
                THEN 'N''' + REPLACE(CAST(COLUMN_NAME AS NVARCHAR(MAX)), '''', '''''') + ''''
                ELSE CAST(COLUMN_NAME AS NVARCHAR(MAX))
            END
        FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_NAME = @TableName
        ORDER BY ORDINAL_POSITION
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '') +
    ');' + CHAR(13) + CHAR(10)
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = @TableName;

PRINT @SQL;
GO

-- Method 3: Quick data export for small tables
-- List all tables with row counts to help you decide which to export
SELECT 
    t.name AS TableName,
    p.rows AS RowCount
FROM sys.tables t
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)  -- Heap or clustered index
    AND t.is_ms_shipped = 0
ORDER BY p.rows DESC;
GO

-- Example: Generate INSERT statements for a specific table (replace with your table)
-- Uncomment and modify the following for each table:

/*
-- For Users table (example)
SELECT 
    'INSERT INTO Users (UserID, Username, Email, Role) VALUES (' +
    CAST(UserID AS VARCHAR(10)) + ', ''' + 
    Username + ''', ''' + 
    Email + ''', ''' + 
    Role + ''');'
FROM Users;
GO
*/
