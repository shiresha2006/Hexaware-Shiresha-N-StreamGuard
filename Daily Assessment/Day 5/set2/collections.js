use bankDB;

// Capped collection (max 1 MB, up to 100 docs)
db.createCollection("activity_logs", { capped: true, size: 1048576, max: 100 });

const logs = [];
for (let i = 1; i <= 20; i++) {
  logs.push({
    customerId: i % 2 === 0 ? "CUST101" : "CUST102",
    event: i % 3 === 0 ? "transfer" : "login",
    ip: `10.0.0.${i}`,
    ts: new Date(Date.now() + i * 60000)
  });
}
db.activity_logs.insertMany(logs);

// Query the last 5 login events for CUST101
db.activity_logs
  .find({ customerId: "CUST101", event: "login" })
  .sort({ ts: -1 })
  .limit(5)
  .pretty();