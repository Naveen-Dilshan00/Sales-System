-- ============================================
-- Script to Export All Table Schemas
-- Run this in SQL Server Management Studio (SSMS)
-- ============================================

-- Instructions:
-- 1. Open SSMS and connect to your SQL Server
-- 2. Select your database (SalesSystem3)
-- 3. Run this script
-- 4. Copy the results and save to a new file: database/01_create_tables.sql

USE SalesSystem3;
GO

-- Get all table creation scripts
SELECT 
    'CREATE TABLE [' + t.TABLE_SCHEMA + '].[' + t.TABLE_NAME + '] (' + CHAR(13) + CHAR(10) +
    STUFF((
        SELECT 
            '    [' + c.COLUMN_NAME + '] ' + 
            c.DATA_TYPE + 
            CASE 
                WHEN c.DATA_TYPE IN ('varchar', 'char', 'nvarchar', 'nchar') 
                THEN '(' + CASE WHEN c.CHARACTER_MAXIMUM_LENGTH = -1 THEN 'MAX' ELSE CAST(c.CHARACTER_MAXIMUM_LENGTH AS VARCHAR(10)) END + ')'
                WHEN c.DATA_TYPE IN ('decimal', 'numeric')
                THEN '(' + CAST(c.NUMERIC_PRECISION AS VARCHAR(10)) + ',' + CAST(c.NUMERIC_SCALE AS VARCHAR(10)) + ')'
                ELSE ''
            END +
            CASE WHEN c.IS_NULLABLE = 'NO' THEN ' NOT NULL' ELSE ' NULL' END +
            CASE 
                WHEN COLUMNPROPERTY(OBJECT_ID(t.TABLE_SCHEMA + '.' + t.TABLE_NAME), c.COLUMN_NAME, 'IsIdentity') = 1 
                THEN ' IDENTITY(1,1)' 
                ELSE '' 
            END +
            CASE 
                WHEN c.COLUMN_DEFAULT IS NOT NULL 
                THEN ' DEFAULT ' + c.COLUMN_DEFAULT 
                ELSE '' 
            END +
            ',' + CHAR(13) + CHAR(10)
        FROM INFORMATION_SCHEMA.COLUMNS c
        WHERE c.TABLE_NAME = t.TABLE_NAME 
        AND c.TABLE_SCHEMA = t.TABLE_SCHEMA
        ORDER BY c.ORDINAL_POSITION
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 0, '') +
    
    -- Add Primary Keys
    ISNULL((
        SELECT 
            '    CONSTRAINT [' + kc.CONSTRAINT_NAME + '] PRIMARY KEY (' +
            STUFF((
                SELECT ', [' + COLUMN_NAME + ']'
                FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
                WHERE CONSTRAINT_NAME = kc.CONSTRAINT_NAME
                ORDER BY ORDINAL_POSITION
                FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') + 
            ')' + CHAR(13) + CHAR(10)
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS kc
        WHERE kc.TABLE_NAME = t.TABLE_NAME 
        AND kc.TABLE_SCHEMA = t.TABLE_SCHEMA
        AND kc.CONSTRAINT_TYPE = 'PRIMARY KEY'
    ), '') +
    
    ');' + CHAR(13) + CHAR(10) + 'GO' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) AS TableScript
FROM INFORMATION_SCHEMA.TABLES t
WHERE t.TABLE_TYPE = 'BASE TABLE'
ORDER BY t.TABLE_NAME;
GO

-- Get all Foreign Key constraints
SELECT 
    'ALTER TABLE [' + fk.TABLE_SCHEMA + '].[' + fk.TABLE_NAME + ']' + CHAR(13) + CHAR(10) +
    'ADD CONSTRAINT [' + fk.CONSTRAINT_NAME + '] FOREIGN KEY (' +
    STUFF((
        SELECT ', [' + COLUMN_NAME + ']'
        FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
        WHERE CONSTRAINT_NAME = fk.CONSTRAINT_NAME
        ORDER BY ORDINAL_POSITION
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') + 
    ')' + CHAR(13) + CHAR(10) +
    'REFERENCES [' + pk.TABLE_SCHEMA + '].[' + pk.TABLE_NAME + '] (' +
    STUFF((
        SELECT ', [' + COLUMN_NAME + ']'
        FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
        WHERE CONSTRAINT_NAME = pk.CONSTRAINT_NAME
        ORDER BY ORDINAL_POSITION
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') + 
    ');' + CHAR(13) + CHAR(10) + 'GO' + CHAR(13) + CHAR(10) AS ForeignKeyScript
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS rc
INNER JOIN INFORMATION_SCHEMA.TABLE_CONSTRAINTS fk 
    ON rc.CONSTRAINT_NAME = fk.CONSTRAINT_NAME
INNER JOIN INFORMATION_SCHEMA.TABLE_CONSTRAINTS pk 
    ON rc.UNIQUE_CONSTRAINT_NAME = pk.CONSTRAINT_NAME
ORDER BY fk.TABLE_NAME;
GO
