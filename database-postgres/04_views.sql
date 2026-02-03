-- 04_views.sql
-- Converted from SQL Server to PostgreSQL

-- View: OrderSummary
CREATE OR REPLACE VIEW vw_OrderSummary AS
SELECT 
    o.order_id,
    a.name AS AgentName,
    s.name AS ShopName,
    sr.name AS SalesRepName,
    p.method AS PaymentMethod,
    p.amount AS PaymentAmount,
    o.status,
    COUNT(oi.product_id) AS TotalItems,
    SUM(oi.quantity) AS TotalQuantity,
    SUM(oi.quantity * oi.price) AS TotalOrderValue,
    MIN(oi.order_date) AS OrderDate
FROM "Order" o
JOIN Agent a ON o.agent_id = a.agent_id
JOIN Shop s ON o.shop_id = s.shop_id
JOIN Sales_Rep sr ON o.sales_rep_id = sr.sales_rep_id
JOIN Payment p ON o.payment_id = p.payment_id
JOIN Order_Item oi ON o.order_id = oi.order_id
GROUP BY 
    o.order_id, 
    a.name, 
    s.name, 
    sr.name, 
    p.method, 
    p.amount, 
    o.status;

-- View: ProductSalesAnalysis
CREATE OR REPLACE VIEW vw_ProductSalesAnalysis AS
SELECT 
    p.product_id,
    p.name AS ProductName,
    s.name AS SupplierName,
    SUM(oi.quantity) AS TotalQuantitySold,
    SUM(oi.quantity * oi.price) AS TotalRevenue,
    COUNT(DISTINCT o.order_id) AS NumberOfOrders,
    COUNT(DISTINCT o.shop_id) AS NumberOfShops
FROM Product p
JOIN Supplier s ON p.supplier_id = s.supplier_id
JOIN Order_Item oi ON p.product_id = oi.product_id
JOIN "Order" o ON oi.order_id = o.order_id
WHERE o.status != 'Cancelled'
GROUP BY 
    p.product_id, 
    p.name, 
    s.name;
