use airflow_data

db.processed_comments.aggregate([
  {
    $group: {
      _id: "$content",
      count: { $sum: 1 }
    }
  },
  {
    $sort: { count: -1 }
  },
  {
    $limit: 5
  },
  {
    $project: {
      _id: 0,
      content: "$_id",
      frequency: "$count"
    }
  }
])



db.processed_comments.aggregate([
  {
    $addFields: {
      content_length: { 
        $strLenCP: { $toString: "$content" }
      }
    }
  },
  {
    $match: {
      content_length: { $lt: 5 }
    }
  },
  {
    $project: {
      author_name: 1,
      content: 1,
      content_length: 1,
      score: 1,
      at: 1
    }
  }
])




db.processed_comments.aggregate([
  {
    $addFields: {
      date_parsed: {
        $cond: {
          if: { $eq: [{ $type: "$at" }, "string"] },
          then: { $dateFromString: { dateString: "$at" } },
          else: "$at"
        }
      }
    }
  },
  {
    $addFields: {
      date_only: {
        $dateToString: {
          format: "%Y-%m-%d",
          date: "$date_parsed"
        }
      }
    }
  },
  {
    $match: {
      score: { $ne: null, $type: "number" }
    }
  },
  {
    $group: {
      _id: "$date_only",
      avg_score: { $avg: "$score" },
      count: { $sum: 1 }
    }
  },
  {
    $addFields: {
      date_timestamp: {
        $dateFromString: {
          dateString: "$_id"
        }
      }
    }
  },
  {
    $project: {
      _id: 0,
      date: "$date_timestamp",
      average_score: { $round: ["$avg_score", 2] },
      total_reviews: "$count"
    }
  },
  {
    $sort: { date: 1 }
  }
])