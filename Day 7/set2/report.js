use bankLoanDB;

db.customers.insertMany([
  { customerId: 1, fullName: "Arjun Rao",    city: "Chennai",   creditScore: 780 },
  { customerId: 2, fullName: "Priya Sharma", city: "Bengaluru", creditScore: 720 },
  { customerId: 3, fullName: "Vikram Menon", city: "Mumbai",    creditScore: 640 },
  { customerId: 4, fullName: "Divya Iyer",   city: "Chennai",   creditScore: 810 },
  { customerId: 5, fullName: "Karthik Nair", city: "Bengaluru", creditScore: 690 }
]);

db.loans.insertMany([
  { loanId: 1, customerId: 1, loanType: "Home Loan",      principalAmount: 5000000, overdueInstalments: 0 },
  { loanId: 2, customerId: 1, loanType: "Car Loan",       principalAmount: 800000,  overdueInstalments: 1 },
  { loanId: 3, customerId: 2, loanType: "Personal Loan",  principalAmount: 400000,  overdueInstalments: 4 },
  { loanId: 4, customerId: 3, loanType: "Business Loan",  principalAmount: 2500000, overdueInstalments: 5 },
  { loanId: 7, customerId: 5, loanType: "Home Loan",      principalAmount: 3500000, overdueInstalments: 4 }
]);

db.repayments.insertMany([
  { repaymentId: 1, loanId: 1, paymentDate: new Date("2026-11-10"), amountPaid: 45000 },
  { repaymentId: 2, loanId: 1, paymentDate: new Date("2026-12-10"), amountPaid: 45000 },
  { repaymentId: 3, loanId: 2, paymentDate: new Date("2026-11-15"), amountPaid: 18000 },
  { repaymentId: 4, loanId: 3, paymentDate: new Date("2026-08-10"), amountPaid: 12000 },
  { repaymentId: 5, loanId: 4, paymentDate: new Date("2026-07-05"), amountPaid: 60000 }
]);

// Pipeline 1: Loans joined with customer profile details
db.loans.aggregate([
  {
    $lookup: {
      from: "customers",
      localField: "customerId",
      foreignField: "customerId",
      as: "customerInfo"
    }
  },
  { $unwind: "$customerInfo" },
  {
    $project: {
      _id: 0,
      loanId: 1,
      loanType: 1,
      principalAmount: 1,
      borrower: "$customerInfo.fullName",
      creditScore: "$customerInfo.creditScore"
    }
  }
]);

// Pipeline 2: Loans joined with all their repayments & total repaid
db.loans.aggregate([
  {
    $lookup: {
      from: "repayments",
      localField: "loanId",
      foreignField: "loanId",
      as: "repaymentHistory"
    }
  },
  {
    $project: {
      _id: 0,
      loanId: 1,
      loanType: 1,
      principalAmount: 1,
      totalRepaid: { $sum: "$repaymentHistory.amountPaid" },
      repaymentCount: { $size: "$repaymentHistory" }
    }
  }
]);

// Pipeline 3: Last (most recent) repayment for each loan
db.loans.aggregate([
  {
    $lookup: {
      from: "repayments",
      let: { lId: "$loanId" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loanId", "$$lId"] } } },
        { $sort: { paymentDate: -1 } },
        { $limit: 1 }
      ],
      as: "lastRepayment"
    }
  },
  {
    $project: {
      _id: 0,
      loanId: 1,
      loanType: 1,
      lastPaymentDate: { $arrayElemAt: ["$lastRepayment.paymentDate", 0] },
      lastAmountPaid:  { $arrayElemAt: ["$lastRepayment.amountPaid", 0] }
    }
  }
]);