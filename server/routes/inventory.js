const express = require("express")
const router = express.Router()

// Get all inventory items
router.get("/", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(`
      SELECT i.*, p.name as product_name, a.name as agent_name, s.name as supplier_name
      FROM Inventory i
      JOIN Product p ON i.product_id = p.product_id
      JOIN Agent a ON i.agent_id = a.agent_id
      JOIN Supplier s ON p.supplier_id = s.supplier_id
    `)
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching inventory:", err)
    res.status(500).json({ error: "Failed to fetch inventory" })
  }
})

// Get inventory by agent ID
router.get("/agent/:id", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      SELECT i.*, p.name as product_name, a.name as agent_name, s.name as supplier_name
      FROM Inventory i
      JOIN Product p ON i.product_id = p.product_id
      JOIN Agent a ON i.agent_id = a.agent_id
      JOIN Supplier s ON p.supplier_id = s.supplier_id
      WHERE i.agent_id = $1
      `,
      [req.params.id]
    )
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching inventory:", err)
    res.status(500).json({ error: "Failed to fetch inventory" })
  }
})

// Get low inventory products
router.get("/low/:threshold", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    // Using the function fn_GetLowInventoryProducts we created in Postgres
    const result = await pool.query(
      "SELECT * FROM fn_GetLowInventoryProducts($1)",
      [req.params.threshold]
    )

    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching low inventory products:", err)
    res.status(500).json({ error: "Failed to fetch low inventory products" })
  }
})

// Add restock inventory endpoint using stored procedure
router.post("/restock", async (req, res) => {
  try {
    const { agent_id, product_id, quantity } = req.body

    if (!agent_id || !product_id) {
      return res.status(400).json({ error: "Agent ID and Product ID are required" })
    }

    if (!quantity || quantity <= 0) {
      return res.status(400).json({ error: "Valid quantity is required" })
    }

    const pool = req.app.locals.pool

    // Call the stored procedure
    // Note: Postgres procedures are called with CALL
    await pool.query(
      "CALL sp_RestockInventory($1, $2, $3)",
      [agent_id, product_id, quantity]
    )

    // Since Procedures don't return data nicely in Postgres like MSSQL, we fetch the updated record manually
    const result = await pool.query(
      `
      SELECT 
          p.name AS ProductName,
          a.name AS AgentName,
          i.quantity AS NewQuantity,
          i.last_update_date AS LastUpdated
      FROM Inventory i
      JOIN Product p ON i.product_id = p.product_id
      JOIN Agent a ON i.agent_id = a.agent_id
      WHERE i.agent_id = $1 AND i.product_id = $2
      `,
      [agent_id, product_id]
    )

    if (result.rows.length > 0) {
      res.json({
        message: "Inventory restocked successfully",
        inventory: result.rows[0],
      })
    } else {
      res.status(500).json({ error: "Failed to restock inventory" })
    }
  } catch (err) {
    console.error("Error restocking inventory:", err)
    res.status(500).json({ error: `Failed to restock inventory: ${err.message}` })
  }
})

module.exports = router
