use retailDB;

db.createCollection("reviews", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["sku", "reviewer", "rating", "comment"],
      properties: {
        sku: { bsonType: "string" },
        reviewer: { bsonType: "string" },
        rating: { bsonType: "int", minimum: 1, maximum: 5 },
        comment: { bsonType: "string" },
        verified: { bsonType: "bool" }
      }
    }
  }
});

db.reviews.insertMany([
  { sku: "SKU001", reviewer: "Arjun", rating: 5, comment: "Smooth wireless mouse", verified: true },
  { sku: "SKU001", reviewer: "Priya", rating: 4, comment: "Good grip, decent battery", verified: true },
  { sku: "SKU002", reviewer: "Karthik", rating: 3, comment: "Fabric is thin", verified: false }
]);

db.reviews.find({ sku: "SKU001" }).pretty();

db.reviews.updateOne(
  { sku: "SKU002", reviewer: "Karthik" },
  { $set: { rating: 4, comment: "Washed well, actually comfortable" } }
);

db.reviews.deleteOne({ sku: "SKU001", reviewer: "Priya" });