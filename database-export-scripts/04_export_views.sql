-- ============================================
-- Script to Export All Views
-- Run this in SQL Server Management Studio (SSMS)
-- ============================================

-- Instructions:
-- 1. Open SSMS and connect to your SQL Server
-- 2. Select your database (SalesSystem3)
-- 3. Run this script
-- 4. Copy the results and save to a new file: database/04_views.sql

USE SalesSystem3;
GO

-- Get all views
SELECT 
    '-- ============================================' + CHAR(13) + CHAR(10) +
    '-- View: ' + SCHEMA_NAME(schema_id) + '.' + name + CHAR(13) + CHAR(10) +
    '-- ============================================' + CHAR(13) + CHAR(10) +
    OBJECT_DEFINITION(object_id) + CHAR(13) + CHAR(10) +
    'GO' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) AS ViewScript
FROM sys.views
WHERE is_ms_shipped = 0
ORDER BY name;
GO
