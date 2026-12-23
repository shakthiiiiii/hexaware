-- Day7 | Shakthi | Adapted practice assignment
USE LogisticsDB;
GO

SELECT
    s.ShipmentID,
    c.CustomerName,
    s.ShipmentDate,
    s.ShippingCost,
    s.Status
FROM Shipments s
INNER JOIN Customers c
    ON s.CustomerID = c.CustomerID
ORDER BY s.ShipmentID;
GO

SELECT
    s.ShipmentID,
    cr.CarrierName,
    cr.ServiceType,
    s.DelayDays,
    s.Status
FROM Shipments s
INNER JOIN Carriers cr
    ON s.CarrierID = cr.CarrierID
ORDER BY s.ShipmentID;
GO

SELECT
    s.ShipmentID,
    cr.CarrierName,
    s.ShipmentDate,
    s.DeliveryDate,
    s.DelayDays,
    s.Status
FROM Shipments s
INNER JOIN Carriers cr
    ON s.CarrierID = cr.CarrierID
WHERE s.DelayDays > 2
ORDER BY s.DelayDays DESC, s.ShipmentID;
GO

SELECT
    s.ShipmentID,
    sh.HubName AS SourceHub,
    dh.HubName AS DestinationHub,
    s.ShippingCost
FROM Shipments s
INNER JOIN Hubs sh
    ON s.SourceHubID = sh.HubID
INNER JOIN Hubs dh
    ON s.DestHubID = dh.HubID
ORDER BY s.ShipmentID;
GO

SELECT
    h.HubID,
    h.HubName,
    h.City,
    h.Region
FROM Hubs h
LEFT JOIN Shipments s
    ON h.HubID = s.SourceHubID
WHERE s.ShipmentID IS NULL
ORDER BY h.HubID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    s.ShipmentID,
    s.ShippingCost,
    s.Status
FROM Customers c
LEFT JOIN Shipments s
    ON c.CustomerID = s.CustomerID
ORDER BY c.CustomerID, s.ShipmentID;
GO

SELECT
    s.ShipmentID,
    s.Status,
    de.EventID,
    de.EventType,
    de.EventTime,
    de.Remarks
FROM Shipments s
LEFT JOIN DeliveryEvents de
    ON s.ShipmentID = de.ShipmentID
ORDER BY s.ShipmentID, de.EventTime;
GO

SELECT
    e.EmployeeID,
    e.EmployeeName AS Employee,
    e.JobTitle,
    ISNULL(sup.EmployeeName, 'No Supervisor (Top Level)') AS Supervisor
FROM Employees e
LEFT JOIN Employees sup
    ON e.SupervisorID = sup.EmployeeID
ORDER BY e.EmployeeID;
GO

SELECT
    s.ShipmentID,
    s.CustomerID,
    s.ShipmentDate,
    s.Status
FROM Shipments s
LEFT JOIN DeliveryEvents de
    ON s.ShipmentID = de.ShipmentID
WHERE de.EventID IS NULL
ORDER BY s.ShipmentID;
GO

SELECT
    h.HubID,
    h.HubName,
    s.ShipmentID,
    s.DestHubID,
    s.ShippingCost,
    s.Status
FROM Hubs h
FULL OUTER JOIN Shipments s
    ON h.HubID = s.SourceHubID
ORDER BY h.HubID, s.ShipmentID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM Customers c
WHERE c.CustomerID IN (
    SELECT s.CustomerID
    FROM Shipments s
    WHERE s.DestHubID IN (4, 5)
)
ORDER BY c.CustomerID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Shipments s
    WHERE s.CustomerID = c.CustomerID
)
ORDER BY c.CustomerID;
GO

SELECT
    cr.CarrierID,
    cr.CarrierName,
    cr.CarrierDelayDays
FROM Carriers cr
WHERE cr.CarrierDelayDays > ANY (
    SELECT s.DelayDays
    FROM Shipments s
)
ORDER BY cr.CarrierDelayDays;
GO

SELECT
    cr.CarrierID,
    cr.CarrierName,
    cr.CarrierDelayDays
FROM Carriers cr
WHERE cr.CarrierDelayDays > ALL (
    SELECT s.DelayDays
    FROM Shipments s
)
ORDER BY cr.CarrierDelayDays;
GO

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE (
    SELECT COUNT(DISTINCT s.DestHubID)
    FROM Shipments s
    WHERE s.CustomerID = c.CustomerID
) = (
    SELECT COUNT(*)
    FROM Hubs
)
ORDER BY c.CustomerID;
GO

SELECT
    cr.CarrierID,
    cr.CarrierName,
    CAST(AVG(CAST(s.DelayDays AS DECIMAL(5, 2))) AS DECIMAL(5, 2)) AS CarrierAvgDelay
FROM Carriers cr
INNER JOIN Shipments s
    ON cr.CarrierID = s.CarrierID
GROUP BY cr.CarrierID, cr.CarrierName
HAVING AVG(CAST(s.DelayDays AS DECIMAL(5, 2))) > (
    SELECT AVG(CAST(DelayDays AS DECIMAL(5, 2)))
    FROM Shipments
)
ORDER BY CarrierAvgDelay DESC;
GO

SELECT DISTINCT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM Customers c
INNER JOIN Shipments s
    ON c.CustomerID = s.CustomerID
WHERE s.DestHubID IN (4, 5)
ORDER BY c.CustomerID;
GO

SELECT DISTINCT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM Customers c
INNER JOIN Shipments s
    ON c.CustomerID = s.CustomerID
ORDER BY c.CustomerID;
GO

SELECT
    h.HubID,
    h.HubName,
    s1.ShipmentID,
    s1.ShippingCost AS SecondHighestShippingCost
FROM Shipments s1
INNER JOIN Hubs h
    ON s1.DestHubID = h.HubID
WHERE s1.ShippingCost = (
    SELECT MAX(s2.ShippingCost)
    FROM Shipments s2
    WHERE s2.DestHubID = s1.DestHubID
      AND s2.ShippingCost < (
          SELECT MAX(s3.ShippingCost)
          FROM Shipments s3
          WHERE s3.DestHubID = s1.DestHubID
      )
)
ORDER BY h.HubID;
GO
