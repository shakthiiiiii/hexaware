USE InsuranceDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ProcessPolicyRenewal
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @OldPremium DECIMAL(10,2);
        DECLARE @NewPremium DECIMAL(10,2);
        DECLARE @RiskLevel VARCHAR(20);
        DECLARE @DueDate DATE;

        SELECT
            @OldPremium = Premium,
            @RiskLevel = RiskLevel,
            @DueDate = DueDate
        FROM dbo.Policy WITH (UPDLOCK, ROWLOCK)
        WHERE PolicyID = @PolicyID
          AND PolicyStatus = 'Active';

        IF @OldPremium IS NULL
            THROW 50011, 'Policy is missing or is not active.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.Claim
            WHERE PolicyID = @PolicyID
              AND ClaimStatus = 'Pending'
        )
            THROW 50012, 'Renewal is blocked because a claim is pending.', 1;

        SET @NewPremium =
            CASE @RiskLevel
                WHEN 'Low' THEN @OldPremium * 1.03
                WHEN 'Medium' THEN @OldPremium * 1.06
                ELSE @OldPremium * 1.10
            END;

        UPDATE dbo.Policy
        SET Premium = @NewPremium,
            DueDate = DATEADD(YEAR, 1, @DueDate)
        WHERE PolicyID = @PolicyID;

        INSERT INTO dbo.PolicyAudit (PolicyID, ActionName, Details)
        VALUES (
            @PolicyID,
            'Policy Renewed',
            CONCAT('Old premium: ', @OldPremium, '; New premium: ', @NewPremium)
        );

        COMMIT TRANSACTION;

        SELECT @PolicyID AS PolicyID,
               @OldPremium AS PreviousPremium,
               @NewPremium AS RenewedPremium;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_CalculateDiscountedPremium
(
    @Premium DECIMAL(10,2),
    @HasNoClaim BIT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @FinalPremium DECIMAL(10,2);

    SET @FinalPremium =
        CASE WHEN @HasNoClaim = 1 THEN @Premium * 0.90
             ELSE @Premium
        END;

    RETURN @FinalPremium;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetAgentQuotes (@AgentID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.PolicyID,
        p.CustomerID,
        p.DueDate,
        p.Premium AS CurrentPremium,
        dbo.fn_CalculateDiscountedPremium(
            p.Premium,
            CASE WHEN NOT EXISTS (
                SELECT 1 FROM dbo.Claim AS cl
                WHERE cl.PolicyID = p.PolicyID
                  AND cl.ClaimStatus = 'Pending'
            ) THEN 1 ELSE 0 END
        ) AS RenewalQuote
    FROM dbo.Policy AS p
    WHERE p.AgentID = @AgentID
      AND p.PolicyStatus = 'Active'
);
GO

EXEC dbo.usp_ProcessPolicyRenewal @PolicyID = 201;


SELECT dbo.fn_CalculateDiscountedPremium(12000, 1) AS DiscountedPremium;
SELECT * FROM dbo.fn_GetAgentQuotes(501);
SELECT * FROM dbo.PolicyAudit ORDER BY AuditID;
GO
