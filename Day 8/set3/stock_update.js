use retailInventoryDB;

// Part 1: Seed product document (run once)
db.products.insertOne({
  _id: 4,
  productName: "4K Monitor",
  category: "Electronics",
  unitPrice: 22000,
  stockQty: 6
});

// Part 2: Atomic single-document stock reservation using $inc + conditional filter
// Only decrements stockQty if at least 2 units are currently available.
const res = db.products.findOneAndUpdate(
  { _id: 4, stockQty: { $gte: 2 } },
  { $inc: { stockQty: -2 } },
  { returnDocument: "after" }
);

if (res) {
  print("Stock reserved atomically. Remaining stock: " + res.stockQty);
} else {
  print("Reservation failed: insufficient stock.");
}

// Part 3: Test insufficient stock guard (requesting 10 when only 4 remain)
const failRes = db.products.findOneAndUpdate(
  { _id: 4, stockQty: { $gte: 10 } },
  { $inc: { stockQty: -10 } },
  { returnDocument: "after" }
);

print("Second attempt result (null = blocked safely): " + failRes);
db.products.find({ _id: 4 });