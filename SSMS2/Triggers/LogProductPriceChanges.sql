CREATE TRIGGER trg_LogProductPriceChanges
ON Product
AFTER UPDATE
AS
BEGIN
    -- Only act if the price was changed
    IF UPDATE(price)
    BEGIN
        INSERT INTO Product_Price_History (product_id, old_price, new_price)
        SELECT d.product_id, d.price, i.price
        FROM deleted d
        INNER JOIN inserted i ON d.product_id = i.product_id
        WHERE d.price <> i.price
    END
END;