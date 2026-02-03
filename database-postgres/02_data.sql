-- 02_data.sql
-- Converted Sample Data for PostgreSQL

-- Sample data for Agent table
INSERT INTO Agent (name, phone_no, location)
VALUES 
    ('John Smith', '555-123-4567', 'New York'),
    ('Maria Garcia', '555-234-5678', 'Los Angeles'),
    ('David Johnson', '555-345-6789', 'Chicago'),
    ('Sarah Lee', '555-456-7890', 'Houston'),
    ('James Brown', '555-567-8901', 'Phoenix'),
    ('Linda Chen', '555-678-9012', 'Philadelphia'),
    ('Robert Kim', '555-789-0123', 'San Antonio'),
    ('Emily Davis', '555-890-1234', 'San Diego'),
    ('Michael Wilson', '555-901-2345', 'Dallas'),
    ('Jennifer Taylor', '555-012-3456', 'San Jose');

-- Sample data for Shop table
INSERT INTO Shop (name, address, phone_number)
VALUES
    ('Downtown Mart', '123 Main St, New York, NY 10001', '212-555-1234'),
    ('West Side Shop', '456 Ocean Ave, Los Angeles, CA 90001', '213-555-2345'),
    ('Windy City Store', '789 Michigan Ave, Chicago, IL 60601', '312-555-3456'),
    ('Gulf Coast Outlet', '101 Texas Blvd, Houston, TX 77001', '713-555-4567'),
    ('Desert Trading Co', '202 Cactus Rd, Phoenix, AZ 85001', '602-555-5678'),
    ('Liberty Market', '303 Independence St, Philadelphia, PA 19101', '215-555-6789'),
    ('Alamo Supplies', '404 River Walk, San Antonio, TX 78201', '210-555-7890'),
    ('Beach Bazaar', '505 Coast Hwy, San Diego, CA 92101', '619-555-8901'),
    ('Lone Star Shop', '606 Cowboy Ln, Dallas, TX 75201', '214-555-9012'),
    ('Silicon Valley Outlet', '707 Tech Blvd, San Jose, CA 95101', '408-555-0123');

-- Sample data for Supplier table
INSERT INTO Supplier (name, phone_number, address)
VALUES
    ('Global Goods Inc.', '800-123-4567', '1000 Industry Pkwy, Detroit, MI 48201'),
    ('Prime Products Ltd.', '800-234-5678', '2000 Commerce Dr, Atlanta, GA 30301'),
    ('Elite Supply Co.', '800-345-6789', '3000 Business Rd, Boston, MA 02101'),
    ('Quality Merchandise Corp.', '800-456-7890', '4000 Trade Blvd, Seattle, WA 98101'),
    ('Standard Distribution Inc.', '800-567-8901', '5000 Logistics Ave, Miami, FL 33101'),
    ('Superior Goods LLC', '800-678-9012', '6000 Industrial St, Denver, CO 80201'),
    ('Premier Supply Chain', '800-789-0123', '7000 Shipping Ln, Portland, OR 97201'),
    ('Reliable Wholesale Group', '800-890-1234', '8000 Warehouse Rd, Minneapolis, MN 55401'),
    ('Fast Track Suppliers', '800-901-2345', '9000 Delivery Dr, Nashville, TN 37201'),
    ('Value Distributors Inc.', '800-012-3456', '1010 Supply Chain Blvd, Charlotte, NC 28201');

-- Sample data for Sales_Rep table
INSERT INTO Sales_Rep (name, territory, phone_number)
VALUES
    ('Alex Johnson', 'Northeast', '888-111-2222'),
    ('Sophia Martinez', 'West Coast', '888-222-3333'),
    ('Thomas Wilson', 'Midwest', '888-333-4444'),
    ('Olivia Thompson', 'South', '888-444-5555'),
    ('William Davis', 'Northwest', '888-555-6666'),
    ('Emma Rodriguez', 'Southwest', '888-666-7777'),
    ('Daniel Harris', 'Southeast', '888-777-8888'),
    ('Ava Jackson', 'Mid-Atlantic', '888-888-9999'),
    ('Christopher Lee', 'Great Lakes', '888-999-0000'),
    ('Mia Gonzalez', 'Rocky Mountain', '888-000-1111');

-- Sample data for Product table
INSERT INTO Product (supplier_id, name, description, price)
VALUES
    (1, 'Premium Coffee Beans', '100% Arabica coffee beans from Colombia, medium roast', 12.99),
    (2, 'Organic Green Tea', 'High-quality loose leaf green tea from Japan', 8.50),
    (3, 'Artisanal Chocolate Bar', 'Dark chocolate with sea salt, 70% cacao', 4.99),
    (4, 'Gourmet Pasta', 'Hand-crafted fettuccine from Italy', 6.75),
    (5, 'Extra Virgin Olive Oil', 'Cold-pressed olive oil from Spain, 500ml bottle', 15.25),
    (6, 'Aged Balsamic Vinegar', 'Traditional balsamic vinegar aged 10 years, 250ml', 18.99),
    (7, 'Specialty Honey', 'Raw wildflower honey from local apiaries, 12oz jar', 9.50),
    (8, 'Artisan Bread', 'Sourdough loaf baked fresh daily', 5.25),
    (9, 'Smoked Salmon', 'Wild-caught Alaskan salmon, hickory smoked, 8oz', 16.75),
    (10, 'Premium Granola', 'Organic oats, nuts and dried fruits, 16oz bag', 7.99);

-- Sample data for Payment table
INSERT INTO Payment (payment_date, method, amount)
VALUES
    ('2025-01-15', 'Credit Card', 250.75),
    ('2025-01-20', 'Bank Transfer', 500.00),
    ('2025-02-03', 'PayPal', 175.50),
    ('2025-02-14', 'Credit Card', 320.00),
    ('2025-03-01', 'Check', 450.25),
    ('2025-03-15', 'Bank Transfer', 600.75),
    ('2025-04-02', 'Credit Card', 200.00),
    ('2025-04-18', 'PayPal', 350.50),
    ('2025-05-05', 'Credit Card', 425.75),
    ('2025-05-12', 'Bank Transfer', 550.00);

-- Sample data for Order table
INSERT INTO "Order" (agent_id, shop_id, sales_rep_id, payment_id, status)
VALUES
    (1, 3, 2, 1, 'Delivered'),
    (2, 5, 4, 2, 'Shipped'),
    (3, 1, 6, 3, 'Processing'),
    (4, 7, 8, 4, 'Delivered'),
    (5, 9, 10, 5, 'Cancelled'),
    (6, 2, 1, 6, 'Delivered'),
    (7, 4, 3, 7, 'Shipped'),
    (8, 6, 5, 8, 'Processing'),
    (9, 8, 7, 9, 'Delivered'),
    (10, 10, 9, 10, 'Shipped');

-- Sample data for Inventory table
INSERT INTO Inventory (product_id, agent_id, quantity, last_update_date)
VALUES
    (1, 1, 250, '2025-05-01'),
    (2, 2, 175, '2025-05-02'),
    (3, 3, 120, '2025-05-03'),
    (4, 4, 300, '2025-05-04'),
    (5, 5, 85, '2025-05-05'),
    (6, 6, 65, '2025-05-06'),
    (7, 7, 150, '2025-05-07'),
    (8, 8, 200, '2025-05-08'),
    (9, 9, 90, '2025-05-09'),
    (10, 10, 110, '2025-05-10');

-- Sample data for Order_Item table
INSERT INTO Order_Item (order_id, product_id, quantity, price, order_date)
VALUES
    (1, 3, 5, 4.99, '2025-01-10'),
    (1, 7, 3, 9.50, '2025-01-10'),
    (2, 5, 2, 15.25, '2025-01-18'),
    (2, 10, 4, 7.99, '2025-01-18'),
    (3, 1, 10, 12.99, '2025-02-01'),
    (4, 8, 15, 5.25, '2025-02-12'),
    (5, 6, 1, 18.99, '2025-02-28'),
    (6, 2, 8, 8.50, '2025-03-10'),
    (7, 4, 5, 6.75, '2025-03-30'),
    (8, 9, 2, 16.75, '2025-04-15'),
    (9, 1, 6, 12.99, '2025-05-01'),
    (10, 3, 12, 4.99, '2025-05-10');
