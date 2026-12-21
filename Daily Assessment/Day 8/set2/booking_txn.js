use airlineDB;

// Part 1: Seed seat document (run once)
db.seats.insertOne({
  _id: "AI-101_3A",
  flightNo: "AI-101",
  seatNo: "3A",
  fare: 5000,
  status: "Available"
});

// Part 2: Atomic booking transaction (run together as one block)
const session = db.getMongo().startSession();
try {
  session.startTransaction({
    readConcern:  { level: "snapshot" },
    writeConcern: { w: "majority" }
  });

  const seatsCol    = session.getDatabase("airlineDB").seats;
  const bookingsCol = session.getDatabase("airlineDB").bookings;

  const seat = seatsCol.findOne({ _id: "AI-101_3A" });
  if (!seat || seat.status !== "Available") {
    throw new Error("Seat is not available for booking.");
  }

  seatsCol.updateOne(
    { _id: "AI-101_3A" },
    { $set: { status: "Booked" } }
  );

  bookingsCol.insertOne({
    flightNo: "AI-101",
    seatId: "AI-101_3A",
    passengerName: "Meera Krishnan",
    farePaid: seat.fare,
    bookedAt: new Date()
  });

  session.commitTransaction();
  print("Booking committed successfully.");
} catch (err) {
  session.abortTransaction();
  print("Booking aborted: " + err.message);
} finally {
  session.endSession();
}