CREATE FUNCTION fn_GetLowInventoryProducts
(
    @ThresholdQuantity INT
)
RETURNS TABLE
AS
RETURN
(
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
    WHERE i.quantity <= @ThresholdQuantity
);