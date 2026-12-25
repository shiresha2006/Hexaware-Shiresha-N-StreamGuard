use("bank_db");

const pipeline = [
  { $match: { operationType: "insert" } }
];

const stream = db.fraud_alerts.watch(pipeline);

print("Listening for new fraud alerts... (Press Ctrl+C to stop)");
while (!stream.isClosed()) {
  const event = stream.tryNext();
  if (event !== null) {
    print("=== NEW FRAUD ALERT ===");
    printjson(event.fullDocument);
  }
}