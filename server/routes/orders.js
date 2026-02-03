const express = require("express")
const router = express.Router()

// Get all orders with summary
router.get("/summary", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    // Note: Converted [Order] to "Order"
    const query = `SELECT o.order_id, o.agent_id, o.sales_rep_id, a.name as AgentName, s.name as ShopName, 
                sr.name as SalesRepName, p.method as PaymentMethod, p.amount as PaymentAmount, 
                o.status, COUNT(oi.product_id) as TotalItems, SUM(oi.quantity) as TotalQuantity, 
                SUM(oi.quantity * oi.price) as TotalOrderValue, MAX(oi.order_date) as OrderDate
                FROM "Order" o
                JOIN Agent a ON o.agent_id = a.agent_id
                JOIN Shop s ON o.shop_id = s.shop_id
                JOIN Sales_Rep sr ON o.sales_rep_id = sr.sales_rep_id
                JOIN Payment p ON o.payment_id = p.payment_id
                JOIN Order_Item oi ON o.order_id = oi.order_id
                GROUP BY o.order_id, o.agent_id, o.sales_rep_id, a.name, s.name, sr.name, p.method, p.amount, o.status`

    const result = await pool.query(query)

    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching order summaries:", err)
    res.status(500).json({ error: "Failed to fetch order summaries" })
  }
})

// Get orders by agent ID
router.get("/agent/:id", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      SELECT o.* FROM "Order" o
      WHERE o.agent_id = $1
      `,
      [req.params.id]
    )
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching orders:", err)
    res.status(500).json({ error: "Failed to fetch orders" })
  }
})

// Add this route to get orders by sales rep ID
router.get("/sales-rep/:id", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      SELECT o.* FROM "Order" o
      WHERE o.sales_rep_id = $1
      `,
      [req.params.id]
    )
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching orders:", err)
    res.status(500).json({ error: "Failed to fetch orders" })
  }
})

// Get order items by order ID
router.get("/:id/items", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      SELECT oi.*, p.name as product_name
      FROM Order_Item oi
      JOIN Product p ON oi.product_id = p.product_id
      WHERE oi.order_id = $1
      `,
      [req.params.id]
    )
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching order items:", err)
    res.status(500).json({ error: "Failed to fetch order items" })
  }
})

// Create new order
router.post("/", async (req, res) => {
  const { agentId, shopId, salesRepId, paymentMethod, paymentAmount, productIds, quantities, prices, orderStatus } =
    req.body

  if (!agentId || !shopId || !salesRepId || !paymentMethod || !paymentAmount || !productIds || !quantities || !prices) {
    return res.status(400).json({ error: "Missing required fields" })
  }

  // Validate arrays have the same length
  if (productIds.length !== quantities.length || productIds.length !== prices.length) {
    return res.status(400).json({ error: "Product IDs, quantities, and prices arrays must have the same length" })
  }

  try {
    const pool = req.app.locals.pool
    const client = await pool.connect()

    // Start a transaction
    try {
      await client.query('BEGIN')

      // 1. Create payment record
      const paymentResult = await client.query(
        `
        INSERT INTO Payment (method, amount, payment_date)
        VALUES ($1, $2, CURRENT_DATE)
        RETURNING payment_id
        `,
        [paymentMethod, paymentAmount]
      )

      const paymentId = paymentResult.rows[0].payment_id

      // 2. Create order record
      const orderResult = await client.query(
        `
        INSERT INTO "Order" (agent_id, shop_id, sales_rep_id, payment_id, status)
        VALUES ($1, $2, $3, $4, $5)
        RETURNING order_id
        `,
        [agentId, shopId, salesRepId, paymentId, orderStatus || "Processing"]
      )

      const orderId = orderResult.rows[0].order_id

      // 3. Create order items (Trigger will handle inventory updates!)
      for (let i = 0; i < productIds.length; i++) {
        const productId = productIds[i]
        const quantity = quantities[i]
        const price = prices[i]

        // Check inventory availability (Still good to check before inserting)
        const inventoryResult = await client.query(
          `
          SELECT quantity FROM Inventory
          WHERE product_id = $1 AND agent_id = $2
          `,
          [productId, agentId]
        )

        if (inventoryResult.rows.length === 0) {
          throw new Error(`No inventory record found for product ID ${productId} and agent ID ${agentId}`)
        }

        const availableQuantity = inventoryResult.rows[0].quantity

        if (availableQuantity < quantity) {
          throw new Error(
            `Insufficient inventory for product ID ${productId}. Available: ${availableQuantity}, Requested: ${quantity}`,
          )
        }

        // Create order item
        await client.query(
          `
          INSERT INTO Order_Item (order_id, product_id, quantity, price, order_date)
          VALUES ($1, $2, $3, $4, CURRENT_DATE)
          `,
          [orderId, productId, quantity, price]
        )

        // NOTE: Manual inventory update removed! 
        // The trigger 'trg_UpdateInventoryAfterOrder' on Order_Item INSERT will handle deducting quantity.
        // It also checks for insufficient inventory inside the DB transaction, adding double safety.
      }

      // Commit the transaction
      await client.query('COMMIT')

      res.status(201).json({ orderId })
    } catch (err) {
      // If there's an error, roll back the transaction
      await client.query('ROLLBACK')
      throw err
    } finally {
      client.release()
    }
  } catch (err) {
    console.error("Error creating order:", err)
    res.status(500).json({ error: err.message || "Failed to create order" })
  }
})

// Update order status
router.patch("/:id/status", async (req, res) => {
  const { status } = req.body

  if (!status) {
    return res.status(400).json({ error: "Status is required" })
  }

  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      UPDATE "Order"
      SET status = $1
      WHERE order_id = $2
      RETURNING *
      `,
      [status, req.params.id]
    )

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Order not found" })
    }

    res.json(result.rows[0])
  } catch (err) {
    console.error("Error updating order status:", err)
    res.status(500).json({ error: "Failed to update order status" })
  }
})

module.exports = router
