

CREATE PROCEDURE [Usp_SC_JobSeeker_Get_CandidateVoluntaryDisclosureTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 SEPT 2022
-- Description	: Get  Voluntary Disclosure 
/* History
Author		Date		Description
Suchit		23-11-22	DisabilityText added
*/
-- =============================================
@CandidateID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		SELECT CM.CandidateID
			,CVDT.CandidateVoluntaryDisclosureTxnID
			,CVDT.DisabilityID
			,CVDT.SupportContactName
			,CVDT.SupportContactPhone
			,CVDT.Relationship
			,CVDT.SupportContactEmail
			,CVDT.IsAuthorizeToDiscuss
			
			,CAT.IsAccomodationRequired
			,CAT.CandidateNotes
			,CAT.CreatedDate
			,CAT.ModifiedDate
			,CAT.IsActive
			,CAT.AccomodationID

			,DM.DisabilityText
		FROM CandidateMaster CM WITH(NOLOCK)		
		LEFT JOIN CandidateVoluntaryDisclosureTxn CVDT WITH(NOLOCK)
			ON CVDT.CandidateID=CM.CandidateID
		LEFT JOIN CandidateAccomodationTxn CAT WITH(NOLOCK)
			ON CAT.CandidateID=CM.CandidateID
		LEFT JOIN DisabilityMaster DM WITH(NOLOCK) 
			ON CVDT.DisabilityID = DM.DisabilityID
		WHERE CM.CandidateID=@CandidateID		
		
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

