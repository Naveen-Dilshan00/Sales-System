CREATE OR ALTER TRIGGER trg_UpdateInventoryAfterOrder
ON Order_Item
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Update inventory quantities for the specific agent who placed the order
    UPDATE Inventory
    SET 
        quantity = Inventory.quantity - inserted.quantity,
        last_update_date = GETDATE()
    FROM Inventory
    INNER JOIN inserted ON Inventory.product_id = inserted.product_id
    INNER JOIN [Order] ON inserted.order_id = [Order].order_id
    WHERE Inventory.agent_id = [Order].agent_id;
    
    -- Optional: Add error handling for insufficient inventory
    -- This checks if any inventory would go negative and raises an error
    IF EXISTS (
        SELECT 1 
        FROM Inventory i
        JOIN inserted ins ON i.product_id = ins.product_id
        JOIN [Order] o ON ins.order_id = o.order_id
        WHERE i.agent_id = o.agent_id
        AND i.quantity < ins.quantity
    )
    BEGIN
        RAISERROR('Insufficient inventory for one or more products', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;