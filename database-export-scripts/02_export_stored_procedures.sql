-- ============================================
-- Script to Export All Stored Procedures
-- Run this in SQL Server Management Studio (SSMS)
-- ============================================

-- Instructions:
-- 1. Open SSMS and connect to your SQL Server
-- 2. Select your database (SalesSystem3)
-- 3. Run this script
-- 4. Copy the results and save to a new file: database/02_stored_procedures.sql

USE SalesSystem3;
GO

-- Get all stored procedures
SELECT 
    OBJECT_DEFINITION(object_id) AS ProcedureDefinition
FROM sys.procedures
WHERE is_ms_shipped = 0
ORDER BY name;
GO

-- Alternative method with more details
SELECT 
    '-- ============================================' + CHAR(13) + CHAR(10) +
    '-- Stored Procedure: ' + SCHEMA_NAME(schema_id) + '.' + name + CHAR(13) + CHAR(10) +
    '-- ============================================' + CHAR(13) + CHAR(10) +
    OBJECT_DEFINITION(object_id) + CHAR(13) + CHAR(10) +
    'GO' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) AS ProcedureScript
FROM sys.procedures
WHERE is_ms_shipped = 0
ORDER BY name;
GO
