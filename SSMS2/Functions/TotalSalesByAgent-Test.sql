
-- Simple test script to verify fn_TotalSalesByAgent function
-- Test for Agent ID 1 with YTD period

-- Test the function with clear output labeling
SELECT 
    'Agent 1' AS Agent,
    '2025-01-01 to 2025-05-31' AS Period,
    dbo.fn_TotalSalesByAgent(1, '2025-01-01', '2025-05-31') AS TotalSales;

-- Test with a different agent for comparison
SELECT 
    'Agent 2' AS Agent,
    '2025-01-01 to 2025-05-31' AS Period,
    dbo.fn_TotalSalesByAgent(2, '2025-01-01', '2025-05-31') AS TotalSales;