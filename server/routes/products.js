const express = require("express")
const router = express.Router()

// Get all products
router.get("/", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(`
      SELECT p.*, s.name as supplier_name
      FROM Product p
      JOIN Supplier s ON p.supplier_id = s.supplier_id
    `)
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching products:", err)
    res.status(500).json({ error: "Failed to fetch products" })
  }
})

// Get products by supplier ID
router.get("/supplier/:id", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      SELECT p.*, s.name as supplier_name
      FROM Product p
      JOIN Supplier s ON p.supplier_id = s.supplier_id
      WHERE p.supplier_id = $1
      `,
      [req.params.id]
    )
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching products:", err)
    res.status(500).json({ error: "Failed to fetch products" })
  }
})

// Get product sales analysis
router.get("/analysis", async (req, res) => {
  try {
    const pool = req.app.locals.pool

    let query = `SELECT * FROM vw_ProductSalesAnalysis`
    let params = []

    // Add filter if supplier_id is provided
    if (req.query.supplier_id) {
      query += ` WHERE "SupplierName" IN (SELECT name FROM Supplier WHERE supplier_id = $1)` // View has "SupplierName" not ID
      params.push(req.query.supplier_id)

      // OR if view has supplier_id (it doesn't in previous step, so we join or filter by name if passed name, but query param is ID)
      // Actually vw_ProductSalesAnalysis (Step 92/104) has: product_id, ProductName, SupplierName.
      // It DOES NOT have supplier_id.
      // So filtering by ID requires joining back or filtering by name if we had name.
      // To keep it simple, I'll assume we can't filter this view by ID efficiently without modifying view.
      // BUT for now, I'll filter by joining with Supplier table in the WHERE clause:
      // query = `SELECT v.* FROM vw_ProductSalesAnalysis v JOIN Product p ON v.product_id = p.product_id WHERE p.supplier_id = $1`
      query = `
        SELECT v.* 
        FROM vw_ProductSalesAnalysis v 
        JOIN Product p ON v.product_id = p.product_id 
        WHERE p.supplier_id = $1
      `
    }

    const result = await pool.query(query, params)

    // Ensure consistent property names in the response
    const formattedResults = result.rows.map((product) => ({
      product_id: product.product_id,
      ProductName: product.productname || product.ProductName,
      SupplierName: product.suppliername || product.SupplierName,
      TotalQuantitySold: product.totalquantitysold || product.TotalQuantitySold,
      TotalRevenue: product.totalrevenue || product.TotalRevenue,
      NumberOfOrders: product.numberoforders || product.NumberOfOrders,
      NumberOfShops: product.numberofshops || product.NumberOfShops,
    }))

    res.json(formattedResults)
  } catch (err) {
    console.error("Error fetching product sales analysis:", err)
    res.status(500).json({ error: "Failed to fetch product sales analysis" })
  }
})

// Get price history for products
router.get("/price-history", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query(`
      SELECT pph.history_id, pph.product_id, p.name as product_name, 
             pph.old_price, pph.new_price, pph.change_date
      FROM Product_Price_History pph
      JOIN Product p ON pph.product_id = p.product_id
      ORDER BY p.product_id, pph.change_date
    `)
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching price history:", err)
    res.status(500).json({ error: "Failed to fetch price history" })
  }
})

// Create new product
router.post("/", async (req, res) => {
  const { supplier_id, name, description, price, initial_quantity = 100 } = req.body

  if (!supplier_id || !name || !price) {
    return res.status(400).json({ error: "Supplier ID, name, and price are required" })
  }

  try {
    const pool = req.app.locals.pool
    const client = await pool.connect()

    try {
      await client.query('BEGIN')

      // 1. Insert the product
      const productResult = await client.query(
        `
        INSERT INTO Product (supplier_id, name, description, price)
        VALUES ($1, $2, $3, $4)
        RETURNING *
        `,
        [supplier_id, name, description || null, price]
      )

      const newProduct = productResult.rows[0]
      console.log("Created new product:", newProduct)

      // 2. Get all agents
      const agentsResult = await client.query(`SELECT agent_id FROM Agent`)
      const agents = agentsResult.rows
      console.log(`Found ${agents.length} agents for inventory creation`)

      // 3. Create inventory entries for each agent
      for (const agent of agents) {
        await client.query(
          `
          INSERT INTO Inventory (product_id, agent_id, quantity, last_update_date)
          VALUES ($1, $2, $3, CURRENT_DATE)
          `,
          [newProduct.product_id, agent.agent_id, initial_quantity]
        )
        console.log(`Created inventory for agent ${agent.agent_id} with quantity ${initial_quantity}`)
      }

      await client.query('COMMIT')
      console.log("Transaction committed successfully")

      res.status(201).json({
        ...newProduct,
        message: `Product created with initial inventory of ${initial_quantity} units for ${agents.length} agents`,
      })
    } catch (err) {
      await client.query('ROLLBACK')
      console.error("Transaction rolled back due to error:", err)
      throw err
    } finally {
      client.release()
    }
  } catch (err) {
    console.error("Error creating product:", err)
    res.status(500).json({ error: `Failed to create product: ${err.message}` })
  }
})

// Update product
router.put("/:id", async (req, res) => {
  const { name, description, price } = req.body

  if (!name || !price) {
    return res.status(400).json({ error: "Name and price are required" })
  }

  try {
    const pool = req.app.locals.pool

    // First update the product
    const updateResult = await pool.query(
      `
      UPDATE Product
      SET name = $1, description = $2, price = $3
      WHERE product_id = $4
      RETURNING *
      `,
      [name, description || null, price, req.params.id]
    )

    if (updateResult.rows.length === 0) {
      return res.status(404).json({ error: "Product not found" })
    }

    // Fetch with supplier name
    const selectResult = await pool.query(
      `
      SELECT p.*, s.name as supplier_name
      FROM Product p
      JOIN Supplier s ON p.supplier_id = s.supplier_id
      WHERE p.product_id = $1
      `,
      [req.params.id]
    )

    // Note: Price history trigger 'trg_LogProductPriceChanges' handles the history insertion automatically in Postgres!
    // We don't need manual insertion here like in the SQL Server code.
    // The trigger compares NEW.price vs OLD.price and inserts if different.

    res.json(selectResult.rows[0])
  } catch (err) {
    console.error("Error updating product:", err)
    res.status(500).json({ error: "Failed to update product" })
  }
})

module.exports = router
