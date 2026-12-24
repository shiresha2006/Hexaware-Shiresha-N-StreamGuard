use("insurance_db");

db.customer_communications.insertMany([
  { customerId: 1, type: "Complaint", subject: "Delay in claim", status: "Unresolved" },
  { customerId: 2, type: "Complaint", subject: "Receipt missing", status: "Resolved" },
  { customerId: 3, type: "Inquiry", subject: "Policy copy", status: "Open" }
]);

db.createView(
  "vw_unresolved_complaints",
  "customer_communications",
  [
    {
      $match: {
        type: "Complaint",
        status: "Unresolved"
      }
    }
  ]
);

db.vw_unresolved_complaints.find().pretty();