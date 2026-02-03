CREATE VIEW vw_OrderSummary
AS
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
FROM [Order] o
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