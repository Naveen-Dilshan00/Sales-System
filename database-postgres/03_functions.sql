-- 03_functions.sql
-- Converted from SQL Server to PostgreSQL

-- Function: GetLowInventoryProducts
CREATE OR REPLACE FUNCTION fn_GetLowInventoryProducts(p_ThresholdQuantity INT)
RETURNS TABLE (
    product_id INT,
    ProductName VARCHAR,
    quantity INT,
    AgentName VARCHAR,
    SupplierName VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        p.product_id,
        p.name AS ProductName,
        i.quantity,
        a.name AS AgentName,
        s.name AS SupplierName
    FROM Inventory i
    JOIN Product p ON i.product_id = p.product_id
    JOIN Agent a ON i.agent_id = a.agent_id
    JOIN Supplier s ON p.supplier_id = s.supplier_id
    WHERE i.quantity <= p_ThresholdQuantity;
END;
$$ LANGUAGE plpgsql;

-- Function: TotalSalesByAgent
CREATE OR REPLACE FUNCTION fn_TotalSalesByAgent(
    p_AgentID INT,
    p_StartDate DATE,
    p_EndDate DATE
)
RETURNS NUMERIC AS $$
DECLARE
    v_TotalSales NUMERIC(10,2);
BEGIN
    SELECT COALESCE(SUM(oi.quantity * oi.price), 0) INTO v_TotalSales
    FROM "Order" o
    JOIN Order_Item oi ON o.order_id = oi.order_id
    WHERE o.agent_id = p_AgentID
    AND oi.order_date BETWEEN p_StartDate AND p_EndDate
    AND o.status != 'Cancelled';
    
    RETURN v_TotalSales;
END;
$$ LANGUAGE plpgsql;
