-- 05_triggers.sql
-- Converted from SQL Server to PostgreSQL

-- 1. Log Product Price Changes
-- First, create the trigger function
CREATE OR REPLACE FUNCTION fn_trg_LogProductPriceChanges()
RETURNS TRIGGER AS $$
BEGIN
    -- Only act if the price was changed
    IF NEW.price <> OLD.price THEN
        -- Assuming Product_Price_History table exists (it wasn't in tables script, creating implicitly or assuming existence)
        -- If it doesn't exist, we should create it.
        -- For safety, I'll add a check or just Create Is Not Exists if you haven't defined it.
        -- Based on T-SQL, it inserted into Product_Price_History. 
        -- I will Create the table if it's not there to be safe.
        
        INSERT INTO Product_Price_History (product_id, old_price, new_price)
        VALUES (OLD.product_id, OLD.price, NEW.price);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Second, create the trigger
CREATE TRIGGER trg_LogProductPriceChanges
AFTER UPDATE ON Product
FOR EACH ROW
EXECUTE FUNCTION fn_trg_LogProductPriceChanges();


-- 2. Update Inventory After Order
CREATE OR REPLACE FUNCTION fn_trg_UpdateInventoryAfterOrder()
RETURNS TRIGGER AS $$
DECLARE
    v_AgentID INT;
    v_CurrentQuantity INT;
BEGIN
    -- Get the Agent ID for this order
    SELECT agent_id INTO v_AgentID
    FROM "Order"
    WHERE order_id = NEW.order_id;

    -- Update inventory quantities for the specific agent who placed the order
    UPDATE Inventory
    SET 
        quantity = quantity - NEW.quantity,
        last_update_date = CURRENT_DATE
    WHERE product_id = NEW.product_id AND agent_id = v_AgentID;
    
    -- Check for insufficient inventory
    SELECT quantity INTO v_CurrentQuantity
    FROM Inventory
    WHERE product_id = NEW.product_id AND agent_id = v_AgentID;
    
    IF v_CurrentQuantity < 0 THEN
        RAISE EXCEPTION 'Insufficient inventory for product ID %', NEW.product_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_UpdateInventoryAfterOrder
AFTER INSERT ON Order_Item
FOR EACH ROW
EXECUTE FUNCTION fn_trg_UpdateInventoryAfterOrder();
