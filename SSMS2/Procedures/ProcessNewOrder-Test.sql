EXEC sp_ProcessNewOrder
    @AgentID = 3,  -- Changed from 1 to 3
    @ShopID = 3,
    @SalesRepID = 2,
    @PaymentMethod = 'Credit Card',
    @PaymentAmount = 150.50,
    @ProductIDs = '1,3',
    @Quantities = '2,5',
    @Prices = '12.99,8.50',
    @OrderStatus = 'Processing';