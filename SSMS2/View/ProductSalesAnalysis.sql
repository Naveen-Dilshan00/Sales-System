CREATE VIEW vw_ProductSalesAnalysis
AS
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
JOIN [Order] o ON oi.order_id = o.order_id
WHERE o.status != 'Cancelled'
GROUP BY 
    p.product_id, 
    p.name, 
    s.name;