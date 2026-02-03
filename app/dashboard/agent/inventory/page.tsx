"use client"

import { useEffect, useState } from "react"

import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import DashboardLayout from "@/components/dashboard-layout"
import { inventoryAPI } from "@/lib/api"
import { toast } from "sonner"

// Update interfaces to match your actual API response
interface Inventory {
  inventory_id: number
  product_id: number
  agent_id: number
  quantity: number
  last_update_date: string
  product_name: string
  supplier_name: string
}

export default function InventoryPage() {
  const [inventory, setInventory] = useState<Inventory[]>([])

  const [loading, setLoading] = useState(true)



  useEffect(() => {
    const fetchData = async () => {
      try {
        // Get the logged-in agent ID
        const storedAgentId = localStorage.getItem("userId")
        if (!storedAgentId) {
          console.error("No agent ID found")
          return
        }

        const parsedAgentId = Number.parseInt(storedAgentId)

        console.log("Fetching inventory data for agent ID:", parsedAgentId)

        // Fetch all inventory data
        const allInventoryData = await inventoryAPI.getAll()
        console.log("All inventory data:", allInventoryData)

        // Filter inventory for this agent
        const filteredInventory = allInventoryData.filter((item: Inventory) => item.agent_id === parsedAgentId)
        console.log("Filtered inventory for agent:", filteredInventory)
        setInventory(filteredInventory)


      } catch (error) {
        console.error("Error fetching inventory data:", error)
        toast.error("Failed to load inventory data", {
          description: "Please check your connection and try again.",
        })
      } finally {
        setLoading(false)
      }
    }

    fetchData()
  }, [])



  return (
    <DashboardLayout role="agent">
      <div className="flex flex-col gap-5">
        <h2 className="text-3xl font-bold tracking-tight">Inventory Management</h2>

        <div className="grid gap-4 md:grid-cols-1">
          <Card>
            <CardHeader>
              <CardTitle>Current Inventory</CardTitle>
              <CardDescription>View and manage your current inventory levels</CardDescription>
            </CardHeader>
            <CardContent>
              {loading ? (
                <p>Loading inventory data...</p>
              ) : inventory.length > 0 ? (
                <div className="rounded-md border">
                  <div className="w-full overflow-auto">
                    <table className="w-full caption-bottom text-sm">
                      <thead className="[&_tr]:border-b">
                        <tr className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                          <th className="h-12 px-4 text-left align-middle font-medium">Product</th>
                          <th className="h-12 px-4 text-left align-middle font-medium">Supplier</th>
                          <th className="h-12 px-4 text-left align-middle font-medium">Quantity</th>
                          <th className="h-12 px-4 text-left align-middle font-medium">Last Updated</th>
                        </tr>
                      </thead>
                      <tbody className="[&_tr:last-child]:border-0">
                        {inventory.map((item) => (
                          <tr
                            key={item.inventory_id}
                            className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted"
                          >
                            <td className="p-4 align-middle">{item.product_name}</td>
                            <td className="p-4 align-middle">{item.supplier_name}</td>
                            <td className="p-4 align-middle">
                              <span
                                className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold ${item.quantity <= 50
                                  ? "bg-red-100 text-red-800"
                                  : item.quantity <= 100
                                    ? "bg-yellow-100 text-yellow-800"
                                    : "bg-green-100 text-green-800"
                                  }`}
                              >
                                {item.quantity}
                              </span>
                            </td>
                            <td className="p-4 align-middle">{new Date(item.last_update_date).toLocaleDateString()}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              ) : (
                <p>No inventory items found for your account.</p>
              )}
            </CardContent>
          </Card>


        </div>
      </div>
    </DashboardLayout>
  )
}
