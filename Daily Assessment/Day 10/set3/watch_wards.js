use("hospital_db");

const pipeline = [
  {
    $match: {
      operationType: "insert",
      "fullDocument.severity": "critical"
    }
  }
];

const stream = db.ward_alerts.watch(pipeline);

print("Watching ward_alerts for critical alerts... (Press Ctrl+C to stop)");
while (!stream.isClosed()) {
  const change = stream.tryNext();
  if (change !== null) {
    printjson({
      ward: change.fullDocument.ward,
      severity: change.fullDocument.severity,
      time: change.fullDocument.createdAt || change.clusterTime
    });
  }
}