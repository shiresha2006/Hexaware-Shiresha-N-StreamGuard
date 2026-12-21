use logisticsDB;

db.carriers.insertMany([
  { carrierId: 1, carrierName: "BlueDart Express", serviceTier: "Air" },
  { carrierId: 2, carrierName: "SwiftFreight",     serviceTier: "Surface" },
  { carrierId: 3, carrierName: "MetroCargo",       serviceTier: "Express" }
]);

db.customers.insertMany([
  { customerId: 1, customerName: "Arjun Rao",    city: "Chennai" },
  { customerId: 2, customerName: "Priya Sharma", city: "Bengaluru" },
  { customerId: 3, customerName: "Vikram Menon", city: "Mumbai" }
]);

db.shipments.insertMany([
  { shipmentId: 1, customerId: 1, carrierId: 1, expectedDays: 2, actualDays: 6, shippingCost: 1500 },
  { shipmentId: 2, customerId: 1, carrierId: 1, expectedDays: 3, actualDays: 6, shippingCost: 1200 },
  { shipmentId: 3, customerId: 1, carrierId: 2, expectedDays: 4, actualDays: 4, shippingCost: 900  },
  { shipmentId: 4, customerId: 1, carrierId: 3, expectedDays: 3, actualDays: 6, shippingCost: 2000 },
  { shipmentId: 5, customerId: 2, carrierId: 2, expectedDays: 2, actualDays: 3, shippingCost: 1400 },
  { shipmentId: 6, customerId: 2, carrierId: 3, expectedDays: 3, actualDays: 5, shippingCost: 1800 }
]);

db.delivery_events.insertMany([
  { shipmentId: 1, status: "Picked Up",        location: "Chennai Hub" },
  { shipmentId: 1, status: "Delivered (Late)", location: "Chennai Hub" },
  { shipmentId: 2, status: "Picked Up",        location: "Chennai Hub" },
  { shipmentId: 3, status: "Delivered",        location: "Mumbai Hub"  }
]);

// Pipeline 1: Shipments with their delivery events
db.shipments.aggregate([
  {
    $lookup: {
      from: "delivery_events",
      localField: "shipmentId",
      foreignField: "shipmentId",
      as: "events"
    }
  },
  { $project: { _id: 0, shipmentId: 1, shippingCost: 1, events: 1 } }
]);

// Pipeline 2: Customers with their shipments
db.customers.aggregate([
  {
    $lookup: {
      from: "shipments",
      localField: "customerId",
      foreignField: "customerId",
      as: "shipmentHistory"
    }
  },
  { $project: { _id: 0, customerName: 1, city: 1, shipmentHistory: 1 } }
]);

// Pipeline 3: Carriers with delay statistics
db.carriers.aggregate([
  {
    $lookup: {
      from: "shipments",
      localField: "carrierId",
      foreignField: "carrierId",
      as: "carrierShipments"
    }
  },
  { $unwind: "$carrierShipments" },
  {
    $group: {
      _id: "$carrierName",
      totalShipments: { $sum: 1 },
      avgDelayDays: {
        $avg: { $subtract: ["$carrierShipments.actualDays", "$carrierShipments.expectedDays"] }
      }
    }
  },
  { $sort: { avgDelayDays: -1 } }
]);