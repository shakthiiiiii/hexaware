USE InsuranceDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LapsePolicies_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PolicyID INT;
    DECLARE @OldStatus VARCHAR(20);

    DECLARE policy_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT PolicyID, PolicyStatus
        FROM dbo.Policy
        WHERE DueDate < CAST(GETDATE() AS DATE)
          AND PolicyStatus = 'Active';

    OPEN policy_cursor;
    FETCH NEXT FROM policy_cursor INTO @PolicyID, @OldStatus;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            BEGIN TRANSACTION;

            UPDATE dbo.Policy
            SET PolicyStatus = 'Lapsed'
            WHERE PolicyID = @PolicyID
              AND PolicyStatus = 'Active';

            IF @@ROWCOUNT = 1
            BEGIN
                INSERT INTO dbo.PolicyStatusLog (PolicyID, OldStatus, NewStatus)
                VALUES (@PolicyID, @OldStatus, 'Lapsed');
            END;

            COMMIT TRANSACTION;
        END TRY
        BEGIN CATCH
            IF XACT_STATE() <> 0
                ROLLBACK TRANSACTION;
            CLOSE policy_cursor;
            DEALLOCATE policy_cursor;
            THROW;
        END CATCH;

        FETCH NEXT FROM policy_cursor INTO @PolicyID, @OldStatus;
    END;

    CLOSE policy_cursor;
    DEALLOCATE policy_cursor;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LapsePolicies_SetBased
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UpdatedPolicies TABLE
    (
        PolicyID INT,
        OldStatus VARCHAR(20),
        NewStatus VARCHAR(20)
    );

    UPDATE dbo.Policy
    SET PolicyStatus = 'Lapsed'
    OUTPUT inserted.PolicyID, deleted.PolicyStatus, inserted.PolicyStatus
        INTO @UpdatedPolicies (PolicyID, OldStatus, NewStatus)
    WHERE DueDate < CAST(GETDATE() AS DATE)
      AND PolicyStatus = 'Active';

    INSERT INTO dbo.PolicyStatusLog (PolicyID, OldStatus, NewStatus)
    SELECT PolicyID, OldStatus, NewStatus
    FROM @UpdatedPolicies;
END;
GO

EXEC dbo.usp_LapsePolicies_Cursor;
SELECT * FROM dbo.PolicyStatusLog ORDER BY LogID;

GO
