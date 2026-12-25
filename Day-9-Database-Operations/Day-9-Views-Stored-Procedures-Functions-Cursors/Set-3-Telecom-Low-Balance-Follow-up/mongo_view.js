use("TelecomMongo");

db.notification_log.drop();

db.notification_log.insertMany([
  { subscriberId: 1, message: "Low balance", read: false, createdAt: new Date() },
  { subscriberId: 1, message: "Recharge reminder", read: false, createdAt: new Date() },
  { subscriberId: 2, message: "Recharge successful", read: true, createdAt: new Date() },
  { subscriberId: 4, message: "Low balance", read: false, createdAt: new Date() },
  { subscriberId: 4, message: "Plan reminder", read: true, createdAt: new Date() }
]);

db.unread_notification_count.drop();

db.createView(
  "unread_notification_count",
  "notification_log",
  [
    { $match: { read: false } },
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
    },
    { $sort: { subscriberId: 1 } }
  ]
);

db.unread_notification_count.find();
