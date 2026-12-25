USE TelecomDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ProcessRecharge
    @SubscriberID INT,
    @PlanID INT,
    @Amount DECIMAL(10,2),
    @NewBalance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @NewBalance = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @Amount IS NULL OR @Amount <= 0
            THROW 50021, 'Recharge amount must be greater than zero.', 1;

        DECLARE @PlanAmount DECIMAL(10,2);
        DECLARE @ValidityDays INT;
        DECLARE @CurrentValidity DATE;

        SELECT
            @PlanAmount = RechargeAmount,
            @ValidityDays = ValidityDays
        FROM dbo.Plan
        WHERE PlanID = @PlanID;

        IF @PlanAmount IS NULL
            THROW 50022, 'Selected recharge plan does not exist.', 1;

        IF @Amount <> @PlanAmount
            THROW 50023, 'Recharge amount must match the selected plan amount.', 1;

        SELECT @CurrentValidity = ValidUntil
        FROM dbo.Subscriber WITH (UPDLOCK, ROWLOCK)
        WHERE SubscriberID = @SubscriberID
          AND SubscriberType = 'Prepaid';

        IF @CurrentValidity IS NULL
            THROW 50024, 'Prepaid subscriber does not exist.', 1;

        UPDATE dbo.Subscriber
        SET Balance = Balance + @Amount,
            PlanID = @PlanID,
            ValidUntil = DATEADD(
                DAY,
                @ValidityDays,
                CASE
                    WHEN ValidUntil < CAST(GETDATE() AS DATE)
                    THEN CAST(GETDATE() AS DATE)
                    ELSE ValidUntil
                END
            )
        WHERE SubscriberID = @SubscriberID;

        INSERT INTO dbo.RechargeHistory (SubscriberID, PlanID, RechargeAmount)
        VALUES (@SubscriberID, @PlanID, @Amount);

        SELECT @NewBalance = Balance
        FROM dbo.Subscriber
        WHERE SubscriberID = @SubscriberID;

        COMMIT TRANSACTION;

        SELECT @NewBalance AS NewBalance, 'Recharge successful' AS Result;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        SET @NewBalance = NULL;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_RemainingValidity (@SubscriberID INT)
RETURNS INT
AS
BEGIN
    DECLARE @DaysLeft INT;

    SELECT @DaysLeft = DATEDIFF(DAY, CAST(GETDATE() AS DATE), ValidUntil)
    FROM dbo.Subscriber
    WHERE SubscriberID = @SubscriberID;

    RETURN COALESCE(@DaysLeft, 0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_RecentRecharges (@SubscriberID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        RechargeID,
        SubscriberID,
        PlanID,
        RechargeAmount,
        RechargeDate
    FROM dbo.RechargeHistory
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargeDate DESC, RechargeID DESC
);
GO

DECLARE @BalanceAfterRecharge DECIMAL(10,2);

EXEC dbo.usp_ProcessRecharge
    @SubscriberID = 1,
    @PlanID = 1,
    @Amount = 199,
    @NewBalance = @BalanceAfterRecharge OUTPUT;

SELECT @BalanceAfterRecharge AS BalanceAfterRecharge;
SELECT dbo.fn_RemainingValidity(1) AS ValidityDaysLeft;
SELECT * FROM dbo.fn_RecentRecharges(1);
GO

GO
