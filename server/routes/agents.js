const express = require("express")
const router = express.Router()

// Get all agents
router.get("/", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query("SELECT * FROM Agent")
    res.json(result.rows)
  } catch (err) {
    console.error("Error fetching agents:", err)
    res.status(500).json({ error: "Failed to fetch agents" })
  }
})

// Get agent by ID
router.get("/:id", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query("SELECT * FROM Agent WHERE agent_id = $1", [req.params.id])

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Agent not found" })
    }

    res.json(result.rows[0])
  } catch (err) {
    console.error("Error fetching agent:", err)
    res.status(500).json({ error: "Failed to fetch agent" })
  }
})

// Create new agent
router.post("/", async (req, res) => {
  const { name, phone_no, location } = req.body

  if (!name) {
    return res.status(400).json({ error: "Agent name is required" })
  }

  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      INSERT INTO Agent (name, phone_no, location)
      VALUES ($1, $2, $3)
      RETURNING *
      `,
      [name, phone_no || null, location || null]
    )

    res.status(201).json(result.rows[0])
  } catch (err) {
    console.error("Error creating agent:", err)
    res.status(500).json({ error: "Failed to create agent" })
  }
})

// Update agent
router.put("/:id", async (req, res) => {
  const { name, phone_no, location } = req.body

  if (!name) {
    return res.status(400).json({ error: "Agent name is required" })
  }

  try {
    const pool = req.app.locals.pool
    const result = await pool.query(
      `
      UPDATE Agent
      SET name = $1, phone_no = $2, location = $3
      WHERE agent_id = $4
      RETURNING *
      `,
      [name, phone_no || null, location || null, req.params.id]
    )

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Agent not found" })
    }

    res.json(result.rows[0])
  } catch (err) {
    console.error("Error updating agent:", err)
    res.status(500).json({ error: "Failed to update agent" })
  }
})

// Delete agent
router.delete("/:id", async (req, res) => {
  try {
    const pool = req.app.locals.pool
    const result = await pool.query("DELETE FROM Agent WHERE agent_id = $1", [req.params.id])

    if (result.rowCount === 0) {
      return res.status(404).json({ error: "Agent not found" })
    }

    res.json({ message: "Agent deleted successfully" })
  } catch (err) {
    console.error("Error deleting agent:", err)
    res.status(500).json({ error: "Failed to delete agent" })
  }
})

module.exports = router
