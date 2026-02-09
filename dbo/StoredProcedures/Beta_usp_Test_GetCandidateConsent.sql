CREATE PROCEDURE [dbo].[Beta_usp_Test_GetCandidateConsent]
    @CandidateId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM AIConsetManagementRequestAttribute WHERE CandidateId = @CandidateId)
        BEGIN
            SELECT CandidateId, Consent AS ConsentDate
            FROM AIConsetManagementRequestAttribute
            WHERE CandidateId = @CandidateId;
        END
        ELSE
        BEGIN
            SELECT CAST(NULL AS INT) AS CandidateId, CAST(NULL AS DATETIME) AS ConsentDate;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;

GO

