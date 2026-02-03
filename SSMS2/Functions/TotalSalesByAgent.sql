CREATE FUNCTION fn_TotalSalesByAgent
(
    @AgentID INT,
    @StartDate DATE,
    @EndDate DATE
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @TotalSales DECIMAL(10,2);
    
    SELECT @TotalSales = ISNULL(SUM(oi.quantity * oi.price), 0)
    FROM [Order] o
    JOIN Order_Item oi ON o.order_id = oi.order_id
    WHERE o.agent_id = @AgentID
    AND oi.order_date BETWEEN @StartDate AND @EndDate
    AND o.status != 'Cancelled';
    
    RETURN @TotalSales;
END;