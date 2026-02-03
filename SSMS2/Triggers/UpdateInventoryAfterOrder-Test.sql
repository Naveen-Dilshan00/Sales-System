-- Test script for the fixed trigger

-- Check inventory before the test
SELECT * FROM Inventory WHERE product_id = 1;

-- Insert a test order item
-- First need to identify the order_id and ensure it belongs to the agent that has the product in inventory
DECLARE @agent_id INT = 9; -- Agent ID that has the product
DECLARE @order_id INT;

-- Find or create an order for this agent
SELECT TOP 1 @order_id = order_id FROM [Order] WHERE agent_id = @agent_id;

-- If no order exists for this agent, create one
IF @order_id IS NULL
BEGIN
    -- First create a payment record (needed for the order FK)
    INSERT INTO Payment (payment_date, method, amount)
    VALUES (GETDATE(), 'Credit Card', 200.00);
    
    DECLARE @payment_id INT = SCOPE_IDENTITY();
    
    -- Create a new order for this agent
    INSERT INTO [Order] (agent_id, shop_id, sales_rep_id, payment_id, status)
    VALUES (@agent_id, 1, 1, @payment_id, 'Processing');
    
    SET @order_id = SCOPE_IDENTITY();
    
    PRINT 'Created new order #' + CAST(@order_id AS VARCHAR) + ' for agent #' + CAST(@agent_id AS VARCHAR);
END
ELSE
    PRINT 'Using existing order #' + CAST(@order_id AS VARCHAR) + ' for agent #' + CAST(@agent_id AS VARCHAR);

-- Insert the order item which should trigger inventory update
INSERT INTO Order_Item (order_id, product_id, quantity, price, order_date)
VALUES (@order_id, 1, 50, 12.99, GETDATE());

-- Check inventory after the trigger fires
SELECT * FROM Inventory WHERE product_id = 1;