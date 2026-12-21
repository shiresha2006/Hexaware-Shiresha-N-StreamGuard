use bankDB;

// Seed sample accounts
db.accounts.insertMany([
  { _id: 101, holderName: "Arjun Rao",    balance: 50000, status: "Active" },
  { _id: 102, holderName: "Priya Sharma", balance: 20000, status: "Active" }
]);

// Multi-document ACID transfer
const session = db.getMongo().startSession();
try {
  session.startTransaction({
    readConcern:  { level: "snapshot" },
    writeConcern: { w: "majority" }
  });

  const accountsCol = session.getDatabase("bankDB").accounts;
  const sender = accountsCol.findOne({ _id: 101 });

  if (!sender || sender.status !== "Active" || sender.balance < 5000) {
    throw new Error("Insufficient balance or inactive account.");
  }

  accountsCol.updateOne({ _id: 101 }, { $inc: { balance: -5000 } });
  accountsCol.updateOne({ _id: 102 }, { $inc: { balance:  5000 } });

  session.getDatabase("bankDB").transactions.insertOne({
    fromAccount: 101,
    toAccount: 102,
    amount: 5000,
    createdAt: new Date()
  });

  session.commitTransaction();
  print("Transfer committed successfully.");
} catch (err) {
  session.abortTransaction();
  print("Transfer aborted: " + err.message);
} finally {
  session.endSession();
}