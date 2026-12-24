// Run in mongosh
use("retail_db");

// Sample data (if collection is empty)
db.orders.insertMany([
  { orderNumber: "ORD-1001", status: "Pending", total: 799 },
  { orderNumber: "ORD-1002", status: "Pending", total: 3499 },
  { orderNumber: "ORD-1003", status: "Shipped", total: 1299 }
]);

// Create view exposing order status counts
db.createView(
  "vw_order_status_counts",
  "orders",
  [
    {
      $group: {
        _id: "$status",
        orderCount: { $sum: 1 },
        totalValue: { $sum: "$total" }
      }
    },
    {
      $project: {
        _id: 0,
        status: "$_id",
        orderCount: 1,
        totalValue: 1
      }
    }
  ]
);

db.vw_order_status_counts.find().pretty();