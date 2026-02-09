

CREATE PROCEDURE [Usp_SC_JobSeeker_Get_CandidateDisclosureTxn]
-- =============================================
-- Author		: Aravindhan 
-- Create date	: 20 DEC 2022
-- Description	: Get Disclosure 

--exec Usp_SC_JobSeeker_Get_CandidateDisclosureTxn 12202
---------------------------------------------
--Revise History 
--- Update  : Vishakha thorave 
-- Create date	: 29 June 2023
-- Description	: Added the serveTxn list 
-- Added talentchannelId by Aravindhan on 04-Jul-2023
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
			,CAT.CandidateAccomodationTxnId
			,DM.DisabilityText

			,CVDT.VeteranDisclosureID
			,CRT.HumanRaceID AS RaceID
			,CET.EthnicityID
			,CGT.GenderID
			,TalentChannelId = 3
			--,CVT.VeteranServeID AS ServedAsID
		FROM CandidateMaster CM WITH(NOLOCK)		
		LEFT JOIN CandidateVoluntaryDisclosureTxn CVDT WITH(NOLOCK)
			ON CVDT.CandidateID=CM.CandidateID
		LEFT JOIN CandidateAccomodationTxn CAT WITH(NOLOCK)
			ON CAT.CandidateID=CM.CandidateID
		LEFT JOIN DisabilityMaster DM WITH(NOLOCK) 
			ON CVDT.DisabilityID = DM.DisabilityID
		LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) 
			ON CRT.CandidateID=CM.CandidateID
		LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) 
			ON CET.CandidateID=CM.CandidateID
		--LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) 
		--	ON CVT.CandidateID=CM.CandidateID
		LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) 
			ON CGT.CandidateID=CM.CandidateID
		WHERE CM.CandidateID=@CandidateID
		
			SELECT CandidateVeteranServeTxnID	
			,VeteranServeID	
			,CandidateID 	
		FROM CandidateVeteranServeTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID			
		
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

