USE TelecomDB;
GO

CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers
AS
SELECT SubscriberID, SubscriberName, Balance, PlanID, ValidUntil
FROM dbo.Subscriber
WHERE SubscriberType = 'Prepaid';
GO

CREATE OR ALTER VIEW dbo.vw_recharge_summary
AS
SELECT
    s.SubscriberID,
    s.SubscriberName,
    COUNT(r.RechargeID) AS RechargeCount,
    COALESCE(SUM(r.RechargeAmount), 0) AS TotalRecharged,
    MAX(r.RechargeDate) AS LastRechargeDate
FROM dbo.Subscriber AS s
LEFT JOIN dbo.RechargeHistory AS r ON r.SubscriberID = s.SubscriberID
GROUP BY s.SubscriberID, s.SubscriberName;
GO

SELECT * FROM dbo.vw_prepaid_subscribers ORDER BY SubscriberID;
SELECT * FROM dbo.vw_recharge_summary ORDER BY SubscriberID;
GO
