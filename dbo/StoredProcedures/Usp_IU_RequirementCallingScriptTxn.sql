CREATE PROCEDURE [Usp_IU_RequirementCallingScriptTxn]
    @RequirementCallingScriptTxnID INT = NULL,  -- NULL for Insert, ID for Update
    @RequirementId INT,
    @CompanyId TINYINT,  -- New Parameter
    @CallingScriptText VARCHAR(MAX),
    @CreatedOrModifiedBy INT,
    @IsActive BIT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM dbo.RequirementCallingScriptTxn WHERE RequirementCallingScriptTxnID = @RequirementCallingScriptTxnID)
        BEGIN
            -- Update existing record
            UPDATE dbo.RequirementCallingScriptTxn
            SET CallingScriptText = @CallingScriptText,
                CompanyId = @CompanyId,  -- Include CompanyId in update
                ModifiedDate = GETDATE(),
                ModifiedBy = @CreatedOrModifiedBy,
                IsActive = @IsActive
            WHERE RequirementCallingScriptTxnID = @RequirementCallingScriptTxnID;
        END
        ELSE
        BEGIN
            -- Insert new record
            INSERT INTO dbo.RequirementCallingScriptTxn (
                RequirementId, CompanyId, CallingScriptText, CreatedDate, CreatedBy, IsActive
            )
            VALUES (
                @RequirementId, @CompanyId, @CallingScriptText, GETDATE(), @CreatedOrModifiedBy, @IsActive
            );

            -- Return the newly inserted ID
            SELECT SCOPE_IDENTITY() AS RequirementCallingScriptTxnID;
        END
    END TRY
    BEGIN CATCH
        -- Error Handling
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

