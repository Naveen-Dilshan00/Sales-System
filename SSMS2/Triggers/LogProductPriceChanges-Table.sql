-- First create a table to store price change history
CREATE TABLE Product_Price_History (
    history_id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    change_date DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);