use retailReturnsDB;

db.returns.insertMany([
  { returnId: 1, product: "Running Shoes",     store: "T Nagar Flagship",   customer: "Ananya Verma", qty: 3, refundAmount: 9000 },
  { returnId: 2, product: "Running Shoes",     store: "Indiranagar Store",  customer: "Vikram Menon", qty: 2, refundAmount: 6000 },
  { returnId: 3, product: "Bluetooth Earbuds", store: "Jubilee Hills Mart", customer: "Priya Sharma", qty: 4, refundAmount: 10000 },
  { returnId: 4, product: "Winter Jacket",     store: "Bandra West Store",  customer: "Divya Iyer",   qty: 2, refundAmount: 8000 }
]);

db.returns_feedback.insertMany([
  { feedbackId: 1, returnId: 1, rating: 4, sentiment: "Neutral",  comment: "Exchange was smooth but size chart was off." },
  { feedbackId: 2, returnId: 2, rating: 2, sentiment: "Negative", comment: "Sole peeled within a week." },
  { feedbackId: 3, returnId: 3, rating: 3, sentiment: "Neutral",  comment: "Refund took 5 days." },
  { feedbackId: 4, returnId: 4, rating: 5, sentiment: "Positive", comment: "Fast pickup and instant refund." }
]);

// Pipeline 1: Combine returns with customer feedback documents
db.returns.aggregate([
  {
    $lookup: {
      from: "returns_feedback",
      localField: "returnId",
      foreignField: "returnId",
      as: "feedback"
    }
  },
  { $unwind: "$feedback" },
  {
    $project: {
      _id: 0,
      returnId: 1,
      product: 1,
      customer: 1,
      rating: "$feedback.rating",
      comment: "$feedback.comment"
    }
  }
]);

// Pipeline 2: Average feedback rating and total refund per product
db.returns.aggregate([
  {
    $lookup: {
      from: "returns_feedback",
      localField: "returnId",
      foreignField: "returnId",
      as: "feedback"
    }
  },
  { $unwind: "$feedback" },
  {
    $group: {
      _id: "$product",
      avgRating: { $avg: "$feedback.rating" },
      totalRefund: { $sum: "$refundAmount" }
    }
  },
  { $sort: { avgRating: 1 } }
]);

// Pipeline 3: Filter Negative/Neutral feedback with refund amount >= 8000
db.returns_feedback.aggregate([
  { $match: { sentiment: { $in: ["Negative", "Neutral"] } } },
  {
    $lookup: {
      from: "returns",
      localField: "returnId",
      foreignField: "returnId",
      as: "returnDetails"
    }
  },
  { $unwind: "$returnDetails" },
  { $match: { "returnDetails.refundAmount": { $gte: 8000 } } },
  {
    $project: {
      _id: 0,
      returnId: 1,
      sentiment: 1,
      product: "$returnDetails.product",
      refundAmount: "$returnDetails.refundAmount",
      comment: 1
    }
  }
]);