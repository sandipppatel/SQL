
CREATE PROCEDURE [Usp_SC_JobSeeker_Get_CandidateLocalSettingsTxn]
@CandidateID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1
                   FROM   CandidateLocalSettingsTxn WITH (NOLOCK)
                   WHERE  Candidateid = @CandidateID)
            BEGIN
                SELECT CLST.CandidateLocalSettingsTxnID,
                       CLST.CandidateID,
                       CLST.LanguageID,
                       CLST.TimeZoneID,
                       CLST.DateFormat,
                       CLST.TimeFormat,
                       TW.IsActivate AS IsTwoFactorActivate
                FROM   CandidateLocalSettingsTxn AS CLST WITH (NOLOCK)
                       LEFT OUTER JOIN
                       CandidateTwoFactorAuthentication AS TW WITH (NOLOCK)
                       ON TW.CandidateID = CLST.CandidateID
                WHERE  CLST.CandidateID = @CandidateID;
            END
        ELSE
            BEGIN
                SELECT IsActivate AS IsTwoFactorActivate
                FROM   CandidateTwoFactorAuthentication WITH (NOLOCK)
                WHERE  CandidateID = @CandidateID;
            END
    END TRY
    BEGIN CATCH
        EXECUTE uspErrorHandling ;
    END CATCH
    SET NOCOUNT OFF;
END

GO

