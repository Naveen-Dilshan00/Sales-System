-- ============================================
-- Script to Export All Triggers
-- Run this in SQL Server Management Studio (SSMS)
-- ============================================

-- Instructions:
-- 1. Open SSMS and connect to your SQL Server
-- 2. Select your database (SalesSystem3)
-- 3. Run this script
-- 4. Copy the results and save to a new file: database/03_triggers.sql

USE SalesSystem3;
GO

-- Get all triggers
SELECT 
    '-- ============================================' + CHAR(13) + CHAR(10) +
    '-- Trigger: ' + t.name + CHAR(13) + CHAR(10) +
    '-- Table: ' + OBJECT_NAME(t.parent_id) + CHAR(13) + CHAR(10) +
    '-- ============================================' + CHAR(13) + CHAR(10) +
    OBJECT_DEFINITION(t.object_id) + CHAR(13) + CHAR(10) +
    'GO' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) AS TriggerScript
FROM sys.triggers t
WHERE t.is_ms_shipped = 0
    AND t.parent_class = 1  -- Object or column triggers
ORDER BY OBJECT_NAME(t.parent_id), t.name;
GO
