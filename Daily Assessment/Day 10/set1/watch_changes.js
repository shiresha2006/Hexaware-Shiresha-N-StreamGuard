// Run in mongosh against a REPLICA SET deployment
use("retail_db");

const pipeline = [
  {
    $match: {
      operationType: { $in: ["insert", "update", "replace"] },
      $or: [
        { "updateDescription.updatedFields.price": { $exists: true } },
        { "fullDocument.price": { $exists: true } }
      ]
    }
  }
];

const changeStream = db.products.watch(pipeline, { fullDocument: "updateLookup" });

print("Watching products collection for price changes... (Press Ctrl+C to stop)");
while (!changeStream.isClosed()) {
  const change = changeStream.tryNext();
  if (change !== null) {
    printjson({
      operation: change.operationType,
      documentId: change.documentKey._id,
      newPrice: change.fullDocument ? change.fullDocument.price : null,
      updatedFields: change.updateDescription ? change.updateDescription.updatedFields : null,
      clusterTime: change.clusterTime
    });
  }
}