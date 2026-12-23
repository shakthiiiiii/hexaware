// Day7 | Shakthi | Adapted practice assignment
use("LogisticsMongoDB");

db.customers.drop();
db.hubs.drop();
db.carriers.drop();
db.shipments.drop();
db.deliveryEvents.drop();

db.createCollection("customers");
db.createCollection("hubs");
db.createCollection("carriers");
db.createCollection("shipments");
db.createCollection("deliveryEvents");

db.customers.insertMany([
  { _id: 101, customerName: "Asha Logistics Pvt Ltd", city: "Chennai", email: "asha@example.com", phone: "9840100101" },
  { _id: 102, customerName: "Bharat Retail Co", city: "Mumbai", email: "bharat@example.com", phone: "9820100102" },
  { _id: 103, customerName: "Crest Electronics", city: "Bengaluru", email: "crest@example.com", phone: "9845100103" },
  { _id: 104, customerName: "Delta Pharma", city: "Hyderabad", email: "delta@example.com", phone: "9848100104" },
  { _id: 105, customerName: "Evergreen Foods", city: "Delhi", email: "evergreen@example.com", phone: "9811100105" },
  { _id: 106, customerName: "Zenith Textiles", city: "Kolkata", email: "zenith@example.com", phone: "9830100106" }
]);

db.hubs.insertMany([
  { _id: 1, hubName: "Chennai Central Hub", city: "Chennai", region: "South" },
  { _id: 2, hubName: "Mumbai West Hub", city: "Mumbai", region: "West" },
  { _id: 3, hubName: "Bengaluru Tech Hub", city: "Bengaluru", region: "South" },
  { _id: 4, hubName: "Delhi North Hub", city: "Delhi", region: "North" },
  { _id: 5, hubName: "Hyderabad South Hub", city: "Hyderabad", region: "South" }
]);

db.carriers.insertMany([
  { _id: 1, carrierName: "SwiftExpress", serviceType: "Express", carrierDelayDays: 1 },
  { _id: 2, carrierName: "BlueCargo", serviceType: "Standard", carrierDelayDays: 3 },
  { _id: 3, carrierName: "FastTrack Freight", serviceType: "Priority", carrierDelayDays: 2 },
  { _id: 4, carrierName: "MetroHaul", serviceType: "Economy", carrierDelayDays: 6 }
]);

db.shipments.insertMany([
  { _id: 1001, customerId: 101, carrierId: 1, sourceHubId: 1, destHubId: 1, shipmentDate: ISODate("2026-11-01"), shippingCost: 1200, delayDays: 0, status: "Delivered" },
  { _id: 1002, customerId: 101, carrierId: 1, sourceHubId: 1, destHubId: 2, shipmentDate: ISODate("2026-11-02"), shippingCost: 2500, delayDays: 1, status: "Delivered" },
  { _id: 1003, customerId: 101, carrierId: 2, sourceHubId: 2, destHubId: 3, shipmentDate: ISODate("2026-11-03"), shippingCost: 2200, delayDays: 3, status: "Delayed" },
  { _id: 1004, customerId: 101, carrierId: 4, sourceHubId: 2, destHubId: 4, shipmentDate: ISODate("2026-11-04"), shippingCost: 3100, delayDays: 5, status: "Delayed" },
  { _id: 1005, customerId: 101, carrierId: 2, sourceHubId: 3, destHubId: 5, shipmentDate: ISODate("2026-11-05"), shippingCost: 2100, delayDays: 4, status: "Delayed" },
  { _id: 1006, customerId: 102, carrierId: 1, sourceHubId: 1, destHubId: 1, shipmentDate: ISODate("2026-11-06"), shippingCost: 1800, delayDays: 1, status: "Delivered" },
  { _id: 1007, customerId: 102, carrierId: 3, sourceHubId: 2, destHubId: 2, shipmentDate: ISODate("2026-11-07"), shippingCost: 1900, delayDays: 2, status: "Delivered" },
  { _id: 1008, customerId: 102, carrierId: 3, sourceHubId: 3, destHubId: 3, shipmentDate: ISODate("2026-11-08"), shippingCost: 1600, delayDays: 0, status: "Delivered" },
  { _id: 1009, customerId: 103, carrierId: 4, sourceHubId: 1, destHubId: 4, shipmentDate: ISODate("2026-11-09"), shippingCost: 2700, delayDays: 4, status: "Delayed" },
  { _id: 1010, customerId: 103, carrierId: 2, sourceHubId: 2, destHubId: 5, shipmentDate: ISODate("2026-11-10"), shippingCost: 1400, delayDays: 3, status: "Delayed" },
  { _id: 1011, customerId: 104, carrierId: 1, sourceHubId: 3, destHubId: 1, shipmentDate: ISODate("2026-11-11"), shippingCost: 950, delayDays: 0, status: "Pending" },
  { _id: 1012, customerId: 104, carrierId: 3, sourceHubId: 1, destHubId: 2, shipmentDate: ISODate("2026-11-12"), shippingCost: 1500, delayDays: 1, status: "Pending" }
]);

db.deliveryEvents.insertMany([
  { _id: 1, shipmentId: 1001, hubId: 1, eventTime: ISODate("2026-11-01T09:00:00Z"), eventType: "Picked Up", remarks: "Package collected from sender" },
  { _id: 2, shipmentId: 1001, hubId: 1, eventTime: ISODate("2026-11-02T14:30:00Z"), eventType: "Delivered", remarks: "Signed by receiver" },
  { _id: 3, shipmentId: 1002, hubId: 1, eventTime: ISODate("2026-11-02T10:00:00Z"), eventType: "Dispatched", remarks: "Left Chennai Central Hub" },
  { _id: 4, shipmentId: 1002, hubId: 2, eventTime: ISODate("2026-11-05T16:00:00Z"), eventType: "Delivered", remarks: "Delivered at Mumbai dock" },
  { _id: 5, shipmentId: 1003, hubId: 2, eventTime: ISODate("2026-11-03T11:00:00Z"), eventType: "Dispatched", remarks: "Left Mumbai West Hub" },
  { _id: 6, shipmentId: 1003, hubId: 3, eventTime: ISODate("2026-11-07T18:00:00Z"), eventType: "Held at Hub", remarks: "Weather delay" },
  { _id: 7, shipmentId: 1003, hubId: 3, eventTime: ISODate("2026-11-09T12:15:00Z"), eventType: "Delivered", remarks: "Delivered after delay" },
  { _id: 8, shipmentId: 1004, hubId: 2, eventTime: ISODate("2026-11-04T08:30:00Z"), eventType: "Picked Up", remarks: "Loaded onto truck" },
  { _id: 9, shipmentId: 1004, hubId: 4, eventTime: ISODate("2026-11-13T17:45:00Z"), eventType: "Delivered", remarks: "Delayed by highway closure" },
  { _id: 10, shipmentId: 1005, hubId: 3, eventTime: ISODate("2026-11-05T10:20:00Z"), eventType: "In Transit", remarks: "En route to Hyderabad" },
  { _id: 11, shipmentId: 1006, hubId: 1, eventTime: ISODate("2026-11-08T13:00:00Z"), eventType: "Delivered", remarks: "Delivered on time" },
  { _id: 12, shipmentId: 1007, hubId: 2, eventTime: ISODate("2026-11-11T15:10:00Z"), eventType: "Delivered", remarks: "Delivered to warehouse" },
  { _id: 13, shipmentId: 1008, hubId: 3, eventTime: ISODate("2026-11-10T11:40:00Z"), eventType: "Delivered", remarks: "Delivered early" },
  { _id: 14, shipmentId: 1009, hubId: 4, eventTime: ISODate("2026-11-17T19:00:00Z"), eventType: "Delivered", remarks: "Delivered late due to traffic" },
  { _id: 15, shipmentId: 1010, hubId: 5, eventTime: ISODate("2026-11-16T14:20:00Z"), eventType: "Delivered", remarks: "Delivered after hub wait" }
]);

print("\n--- Pipeline 1: Shipments with Delivery Events ---");
printjson(
  db.shipments.aggregate([
    {
      $lookup: {
        from: "deliveryEvents",
        localField: "_id",
        foreignField: "shipmentId",
        as: "events"
      }
    },
    {
      $project: {
        _id: 1,
        status: 1,
        delayDays: 1,
        shippingCost: 1,
        eventCount: { $size: "$events" },
        events: { eventType: 1, eventTime: 1, remarks: 1 }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

print("\n--- Pipeline 2: Customers with Their Shipments ---");
printjson(
  db.customers.aggregate([
    {
      $lookup: {
        from: "shipments",
        localField: "_id",
        foreignField: "customerId",
        as: "customerShipments"
      }
    },
    {
      $project: {
        _id: 1,
        customerName: 1,
        city: 1,
        totalShipments: { $size: "$customerShipments" },
        totalShippingCost: { $sum: "$customerShipments.shippingCost" },
        customerShipments: { _id: 1, status: 1, shippingCost: 1, delayDays: 1 }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

print("\n--- Pipeline 3: Carriers with Delay Statistics ---");
printjson(
  db.carriers.aggregate([
    {
      $lookup: {
        from: "shipments",
        localField: "_id",
        foreignField: "carrierId",
        as: "carrierShipments"
      }
    },
    { $unwind: "$carrierShipments" },
    {
      $group: {
        _id: "$_id",
        carrierName: { $first: "$carrierName" },
        serviceType: { $first: "$serviceType" },
        totalShipments: { $sum: 1 },
        avgDelayDays: { $avg: "$carrierShipments.delayDays" },
        maxDelayDays: { $max: "$carrierShipments.delayDays" },
        delayedOver2Days: {
          $sum: {
            $cond: [{ $gt: ["$carrierShipments.delayDays", 2] }, 1, 0]
          }
        }
      }
    },
    {
      $project: {
        _id: 1,
        carrierName: 1,
        serviceType: 1,
        totalShipments: 1,
        avgDelayDays: { $round: ["$avgDelayDays", 2] },
        maxDelayDays: 1,
        delayedOver2Days: 1
      }
    },
    { $sort: { avgDelayDays: -1 } }
  ]).toArray()
);
