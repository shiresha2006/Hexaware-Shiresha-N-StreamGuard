use retailDB;

db.orders.insertMany([
  { orderId: 1, customer: "Arjun Rao",    city: "Chennai",   orderDate: new Date("2026-10-05"), status: "Completed", items: [{ product: "Laptop Pro", qty: 1, price: 60000 }, { product: "Wireless Mouse", qty: 2, price: 1000 }] },
  { orderId: 2, customer: "Arjun Rao",    city: "Chennai",   orderDate: new Date("2026-10-18"), status: "Completed", items: [{ product: "Office Chair", qty: 1, price: 8000 }, { product: "Mechanical Keyboard", qty: 1, price: 3000 }] },
  { orderId: 3, customer: "Arjun Rao",    city: "Chennai",   orderDate: new Date("2026-11-02"), status: "Completed", items: [{ product: "Coffee Maker", qty: 2, price: 4000 }] },
  { orderId: 4, customer: "Arjun Rao",    city: "Chennai",   orderDate: new Date("2026-12-01"), status: "Pending",   items: [{ product: "Wireless Mouse", qty: 3, price: 1000 }] },
  { orderId: 5, customer: "Priya Sharma", city: "Bengaluru", orderDate: new Date("2026-10-18"), status: "Completed", items: [{ product: "Laptop Pro", qty: 1, price: 60000 }, { product: "Standing Desk", qty: 1, price: 15000 }] },
  { orderId: 6, customer: "Priya Sharma", city: "Bengaluru", orderDate: new Date("2026-11-15"), status: "Completed", items: [{ product: "Office Chair", qty: 2, price: 8000 }] },
  { orderId: 7, customer: "Vikram Menon", city: "Chennai",   orderDate: new Date("2026-12-05"), status: "Pending",   items: [{ product: "Mechanical Keyboard", qty: 2, price: 3000 }, { product: "Coffee Maker", qty: 1, price: 4000 }] }
]);

// Pipeline 1: Month-wise sales
db.orders.aggregate([
  { $match: { status: { $in: ["Completed", "Pending"] } } },
  { $unwind: "$items" },
  {
    $group: {
      _id: { $dateToString: { format: "%Y-%m", date: "$orderDate" } },
      monthlySales: { $sum: { $multiply: ["$items.qty", "$items.price"] } }
    }
  },
  { $sort: { _id: 1 } }
]);

// Pipeline 2: Top products by revenue
db.orders.aggregate([
  { $match: { status: { $in: ["Completed", "Pending"] } } },
  { $unwind: "$items" },
  {
    $group: {
      _id: "$items.product",
      totalUnits: { $sum: "$items.qty" },
      totalRevenue: { $sum: { $multiply: ["$items.qty", "$items.price"] } }
    }
  },
  { $sort: { totalRevenue: -1 } },
  { $limit: 5 }
]);

// Pipeline 3: Average basket value per city
db.orders.aggregate([
  { $match: { status: { $in: ["Completed", "Pending"] } } },
  { $unwind: "$items" },
  {
    $group: {
      _id: { orderId: "$orderId", city: "$city" },
      orderTotal: { $sum: { $multiply: ["$items.qty", "$items.price"] } }
    }
  },
  {
    $group: {
      _id: "$_id.city",
      avgBasketValue: { $avg: "$orderTotal" }
    }
  },
  { $sort: { avgBasketValue: -1 } }
]);