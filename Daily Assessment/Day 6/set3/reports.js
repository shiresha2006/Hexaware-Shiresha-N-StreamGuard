use telecomDB;

db.usage_events.insertMany([
  { eventId: 1, subscriberId: 1, tower: "TWR-CHN-01", eventTime: new Date("2026-12-20T09:15:00Z"), sessionMins: 12, dataMb: 120 },
  { eventId: 2, subscriberId: 2, tower: "TWR-CHN-01", eventTime: new Date("2026-12-20T09:45:00Z"), sessionMins: 18, dataMb: 240 },
  { eventId: 3, subscriberId: 3, tower: "TWR-BLR-02", eventTime: new Date("2026-12-20T10:10:00Z"), sessionMins: 25, dataMb: 350 },
  { eventId: 4, subscriberId: 4, tower: "TWR-CHN-01", eventTime: new Date("2026-12-20T10:30:00Z"), sessionMins: 15, dataMb: 200 },
  { eventId: 5, subscriberId: 5, tower: "TWR-MUM-03", eventTime: new Date("2026-12-20T14:20:00Z"), sessionMins: 30, dataMb: 480 },
  { eventId: 6, subscriberId: 6, tower: "TWR-BLR-02", eventTime: new Date("2026-12-20T14:50:00Z"), sessionMins: 10, dataMb: 90  },
  { eventId: 7, subscriberId: 7, tower: "TWR-CHN-01", eventTime: new Date("2026-12-20T18:05:00Z"), sessionMins: 20, dataMb: 310 }
]);

// Pipeline 1: Hourly usage (event count & total MB per hour)
db.usage_events.aggregate([
  {
    $group: {
      _id: { $hour: "$eventTime" },
      eventCount: { $sum: 1 },
      totalDataMb: { $sum: "$dataMb" }
    }
  },
  { $sort: { _id: 1 } }
]);

// Pipeline 2: Average session length (in minutes)
db.usage_events.aggregate([
  {
    $group: {
      _id: null,
      avgSessionMins: { $avg: "$sessionMins" },
      totalSessions: { $sum: 1 }
    }
  }
]);

// Pipeline 3: Busiest cell tower
db.usage_events.aggregate([
  {
    $group: {
      _id: "$tower",
      eventCount: { $sum: 1 },
      totalDataMb: { $sum: "$dataMb" }
    }
  },
  { $sort: { eventCount: -1 } },
  { $limit: 1 }
]);