-- Option 1: Fix the stored procedure to work with the current data structure
-- Here we'll modify it to process the order only if inventory exists (but from any agent)

CREATE OR ALTER PROCEDURE sp_ProcessNewOrder
    @AgentID INT,
    @ShopID INT,
    @SalesRepID INT,
    @PaymentMethod VARCHAR(50),
    @PaymentAmount DECIMAL(10,2),
    @ProductIDs VARCHAR(MAX),
    @Quantities VARCHAR(MAX),
    @Prices VARCHAR(MAX),
    @OrderStatus VARCHAR(50) = 'Processing'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Variables for parsing CSV lists
    DECLARE @ProductID INT, @Quantity INT, @Price DECIMAL(10,2);
    DECLARE @Pos1 INT, @Pos2 INT, @Pos3 INT;
    DECLARE @OrderID INT, @PaymentID INT;
    DECLARE @OrderDate DATE = GETDATE();
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Create payment record
        INSERT INTO Payment (payment_date, method, amount)
        VALUES (@OrderDate, @PaymentMethod, @PaymentAmount);
        
        SET @PaymentID = SCOPE_IDENTITY();
        
        -- Create order record
        INSERT INTO [Order] (agent_id, shop_id, sales_rep_id, payment_id, status)
        VALUES (@AgentID, @ShopID, @SalesRepID, @PaymentID, @OrderStatus);
        
        SET @OrderID = SCOPE_IDENTITY();
        
        -- Parse the CSV lists and insert order items
        SET @ProductIDs = @ProductIDs + ',';
        SET @Quantities = @Quantities + ',';
        SET @Prices = @Prices + ',';
        
        SET @Pos1 = 1;
        SET @Pos2 = 1;
        SET @Pos3 = 1;
        
        WHILE CHARINDEX(',', @ProductIDs, @Pos1) > 0 AND 
              CHARINDEX(',', @Quantities, @Pos2) > 0 AND 
              CHARINDEX(',', @Prices, @Pos3) > 0
        BEGIN
            SET @ProductID = CAST(SUBSTRING(@ProductIDs, @Pos1, CHARINDEX(',', @ProductIDs, @Pos1) - @Pos1) AS INT);
            SET @Pos1 = CHARINDEX(',', @ProductIDs, @Pos1) + 1;
            
            SET @Quantity = CAST(SUBSTRING(@Quantities, @Pos2, CHARINDEX(',', @Quantities, @Pos2) - @Pos2) AS INT);
            SET @Pos2 = CHARINDEX(',', @Quantities, @Pos2) + 1;
            
            SET @Price = CAST(SUBSTRING(@Prices, @Pos3, CHARINDEX(',', @Prices, @Pos3) - @Pos3) AS DECIMAL(10,2));
            SET @Pos3 = CHARINDEX(',', @Prices, @Pos3) + 1;
            
            -- Find an agent with enough inventory for this product
            DECLARE @InventoryAgentID INT;
            
            SELECT TOP 1 @InventoryAgentID = agent_id 
            FROM Inventory 
            WHERE product_id = @ProductID AND quantity >= @Quantity
            ORDER BY quantity DESC;
            
            IF @InventoryAgentID IS NOT NULL
            BEGIN
                -- Insert order item
                INSERT INTO Order_Item (order_id, product_id, quantity, price, order_date)
                VALUES (@OrderID, @ProductID, @Quantity, @Price, @OrderDate);
                
                -- Update inventory for the agent who has the product
                UPDATE Inventory
                SET quantity = quantity - @Quantity,
                    last_update_date = @OrderDate
                WHERE product_id = @ProductID AND agent_id = @InventoryAgentID;
            END
            ELSE
            BEGIN
                -- Roll back if not enough inventory anywhere
                ROLLBACK;
                RAISERROR('Insufficient inventory for product ID %d', 16, 1, @ProductID);
                RETURN;
            END
        END
        
        COMMIT;
        
        SELECT @OrderID AS NewOrderID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;

-- Option 2: Make sure agent 1 has inventory for product 3
-- Run this if you want to stick with the original stored procedure logic

INSERT INTO Inventory (product_id, agent_id, quantity, last_update_date)
VALUES (3, 1, 10, GETDATE());


