CREATE PROCEDURE [dbo].[Beta_usp_Test_SetCandidateConsent]
    @CandidateId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM AIConsetManagementRequestAttribute WHERE CandidateId = @CandidateId)
        BEGIN
            UPDATE AIConsetManagementRequestAttribute
            SET Consent = GETDATE()
            WHERE CandidateId = @CandidateId;
        END
        ELSE
        BEGIN
            INSERT INTO AIConsetManagementRequestAttribute (CandidateId, Consent)
            VALUES (@CandidateId, GETDATE());
        END

        SELECT 'Consent recorded successfully' AS Result;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS Result;
    END CATCH
END;

GO

