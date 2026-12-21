use insuranceDB;

db.claims_notes.insertMany([
  { claimId: "CLM-101", status: "Settled",  damageCategory: "Collision",    settlementDays: 12, note: "Front bumper replaced." },
  { claimId: "CLM-102", status: "Settled",  damageCategory: "Flood",        settlementDays: 20, note: "Engine water damage verified." },
  { claimId: "CLM-103", status: "Approved", damageCategory: "Collision",    settlementDays: 8,  note: "Approved for cashless repair." },
  { claimId: "CLM-104", status: "Pending",  damageCategory: "Hospital",     settlementDays: null, note: "Awaiting discharge summary." },
  { claimId: "CLM-105", status: "Settled",  damageCategory: "Hospital",     settlementDays: 10, note: "Reimbursement completed." },
  { claimId: "CLM-106", status: "Approved", damageCategory: "Flood",        settlementDays: 14, note: "Partial payout approved." },
  { claimId: "CLM-107", status: "Rejected", damageCategory: "Theft",        settlementDays: 6,  note: "Missing police FIR copy." },
  { claimId: "CLM-108", status: "Settled",  damageCategory: "Collision",    settlementDays: 16, note: "Windshield & door repaired." }
]);

// Pipeline 1: Claims per status
db.claims_notes.aggregate([
  { $group: { _id: "$status", claimCount: { $sum: 1 } } },
  { $sort: { claimCount: -1 } }
]);

// Pipeline 2: Average settlement time (ignoring null / unsettled claims)
db.claims_notes.aggregate([
  { $match: { settlementDays: { $ne: null } } },
  {
    $group: {
      _id: null,
      avgSettlementDays: { $avg: "$settlementDays" },
      claimsCounted: { $sum: 1 }
    }
  }
]);

// Pipeline 3: Top three damage categories
db.claims_notes.aggregate([
  { $group: { _id: "$damageCategory", totalClaims: { $sum: 1 } } },
  { $sort: { totalClaims: -1 } },
  { $limit: 3 }
]);