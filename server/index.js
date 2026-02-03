const express = require("express")
const cors = require("cors")

const dotenv = require("dotenv")

// Import routes
const agentsRoutes = require("./routes/agents")
const inventoryRoutes = require("./routes/inventory")
const ordersRoutes = require("./routes/orders")
const productsRoutes = require("./routes/products")
const usersRoutes = require("./routes/users") // Add this line
const biRoutes = require("./routes/business-intelligence") // Add this line

// Load environment variables
dotenv.config()

const app = express()
const PORT = process.env.PORT || 5000 // Use a different port than SQL Server

// Middleware
app.use(cors())
app.use(express.json())

const { Pool } = require("pg")

// SQL Server Configuration (Replaced with PostgreSQL)
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.NODE_ENV === "production" ? { rejectUnauthorized: false } : false,
})

// Store pool in app locals for route access
app.locals.pool = pool

// Test database connection
async function testConnection() {
  try {
    const client = await pool.connect()
    console.log("Connected to PostgreSQL successfully!")
    client.release()
  } catch (err) {
    console.error("Database connection failed:", err)
  }
}

testConnection()

// API Routes
app.use("/api/agents", agentsRoutes)
app.use("/api/inventory", inventoryRoutes)
app.use("/api/orders", ordersRoutes)
app.use("/api/products", productsRoutes)
app.use("/api/users", usersRoutes) // Add this line
app.use("/api/bi", biRoutes) // Add this line

// Root route
app.get("/", (req, res) => {
  res.json({ message: "Sales System API is running!" })
})

// Start server only if run directly
if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`)
  })
}

module.exports = app
