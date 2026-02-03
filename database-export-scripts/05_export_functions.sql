-- ============================================
-- Script to Export All User-Defined Functions
-- Run this in SQL Server Management Studio (SSMS)
-- ============================================

-- Instructions:
-- 1. Open SSMS and connect to your SQL Server
-- 2. Select your database (SalesSystem3)
-- 3. Run this script
-- 4. Copy the results and save to a new file: database/05_functions.sql

USE SalesSystem3;
GO

-- Get all user-defined functions (scalar, inline table-valued, and multi-statement table-valued)
SELECT 
    '-- ============================================' + CHAR(13) + CHAR(10) +
    '-- Function: ' + SCHEMA_NAME(schema_id) + '.' + name + CHAR(13) + CHAR(10) +
    '-- Type: ' + 
    CASE type
        WHEN 'FN' THEN 'Scalar Function'
        WHEN 'IF' THEN 'Inline Table-Valued Function'
        WHEN 'TF' THEN 'Multi-Statement Table-Valued Function'
        ELSE 'Unknown'
    END + CHAR(13) + CHAR(10) +
    '-- ============================================' + CHAR(13) + CHAR(10) +
    OBJECT_DEFINITION(object_id) + CHAR(13) + CHAR(10) +
    'GO' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) AS FunctionScript
FROM sys.objects
WHERE type IN ('FN', 'IF', 'TF')  -- Scalar, Inline TVF, Multi-statement TVF
    AND is_ms_shipped = 0
ORDER BY name;
GO
