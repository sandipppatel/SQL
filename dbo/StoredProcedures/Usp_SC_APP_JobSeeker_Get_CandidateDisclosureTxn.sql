
CREATE PROCEDURE [Usp_SC_APP_JobSeeker_Get_CandidateDisclosureTxn]
-- =============================================
-- Author		: Toseef  
-- Create date	: 06 Nov 2023
-- Description	: Get Disclosure 
--exec Usp_SC_APP_JobSeeker_Get_CandidateDisclosureTxn 1252331
-- =============================================
@CandidateID INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT TOP 1
            CM.CandidateID,
            CVDT.CandidateVoluntaryDisclosureTxnID,
            CVDT.DisabilityID,
            CVDT.SupportContactName,
            CVDT.SupportContactPhone,
            CVDT.Relationship,
            CVDT.SupportContactEmail,
            CVDT.IsAuthorizeToDiscuss,
            CAT.IsAccomodationRequired,
            CAT.CandidateNotes,
            CAT.CreatedDate,
            CAT.ModifiedDate,
            CAT.IsActive,
            CAT.AccomodationID,
            CAT.CandidateAccomodationTxnId,
            DM.DisabilityText,
            CVDT.VeteranDisclosureID,
            CRT.HumanRaceID AS RaceID,
            CET.EthnicityID,
            CGT.GenderID,
            TalentChannelId = 3,
            VeteranServeIDs = STUFF(
                (
                    SELECT ',' + CAST(VeteranServeID AS VARCHAR(10))
                    FROM CandidateVeteranServeTxn WITH(NOLOCK)
                    WHERE CandidateID = @CandidateID
                    FOR XML PATH(''), TYPE
                ).value('.', 'VARCHAR(MAX)'),
                1,
                1,
                ''
            )
        FROM CandidateMaster CM WITH(NOLOCK)
        LEFT JOIN CandidateVoluntaryDisclosureTxn CVDT WITH(NOLOCK)
            ON CVDT.CandidateID = CM.CandidateID
        LEFT JOIN CandidateAccomodationTxn CAT WITH(NOLOCK)
            ON CAT.CandidateID = CM.CandidateID
        LEFT JOIN DisabilityMaster DM WITH(NOLOCK)
            ON CVDT.DisabilityID = DM.DisabilityID
        LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK)
            ON CRT.CandidateID = CM.CandidateID
        LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK)
            ON CET.CandidateID = CM.CandidateID
        LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK)
            ON CGT.CandidateID = CM.CandidateID
        WHERE CM.CandidateID = @CandidateID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

