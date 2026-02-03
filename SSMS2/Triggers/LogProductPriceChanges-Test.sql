-- Update a product price
UPDATE Product SET price = price + 10 WHERE product_id = 1;

-- Check if price change was logged
SELECT * FROM Product_Price_History;