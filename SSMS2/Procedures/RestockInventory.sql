CREATE PROCEDURE sp_RestockInventory
    @AgentID INT,
    @ProductID INT,
    @QuantityToAdd INT
AS
BEGIN
    SET NOCOUNT ON;
    
    IF NOT EXISTS (SELECT 1 FROM Inventory WHERE agent_id = @AgentID AND product_id = @ProductID)
    BEGIN
        -- Create new inventory record if it doesn't exist
        INSERT INTO Inventory (product_id, agent_id, quantity, last_update_date)
        VALUES (@ProductID, @AgentID, @QuantityToAdd, GETDATE());
    END
    ELSE
    BEGIN
        -- Update existing inventory
        UPDATE Inventory
        SET quantity = quantity + @QuantityToAdd,
            last_update_date = GETDATE()
        WHERE agent_id = @AgentID AND product_id = @ProductID;
    END
    
    -- Return the updated inventory
    SELECT 
        p.name AS ProductName,
        a.name AS AgentName,
        i.quantity AS NewQuantity,
        i.last_update_date AS LastUpdated
    FROM Inventory i
    JOIN Product p ON i.product_id = p.product_id
    JOIN Agent a ON i.agent_id = a.agent_id
    WHERE i.agent_id = @AgentID AND i.product_id = @ProductID;
END;