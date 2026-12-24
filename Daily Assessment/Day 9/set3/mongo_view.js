use("telecom_db");

db.notification_logs.insertMany([
  { subscriberId: 1, message: "Low balance", read: false },
  { subscriberId: 1, message: "Recharge successful", read: true },
  { subscriberId: 3, message: "Low balance", read: false },
  { subscriberId: 3, message: "Validity expiring", read: false }
]);

db.createView(
  "vw_unread_notifications_per_subscriber",
  "notification_logs",
  [
    {
      $match: { read: false }
    },
    {
      $group: {
        _id: "$subscriberId",
        unreadCount: { $sum: 1 }
      }
    },
    {
      $project: {
        _id: 0,
        subscriberId: "$_id",
        unreadCount: 1
      }
    }
  ]
);

db.vw_unread_notifications_per_subscriber.find().pretty();