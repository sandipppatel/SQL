
CREATE PROCEDURE [dbo].[usp_HR_HiringMail]
	/*
Author		: Haresh
Updated On	: 24/12/2015
Description : usp_HR_HiringMail Details... 
Parameters	: Exec [usp_HR_HiringMail]  28327,145537
 */
	(
	@RequirementID INT = NULL
	,@CandidateID INT = NULL
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @SendEmail VARCHAR(255) = NULL
		DECLARE @SendCandidateIDs INT = 0
		DECLARE @RemainingSendEmail VARCHAR(255) = NULL
		DECLARE @RemainingCandidateIDs INT = 0

		--CHECK IF EMAIL IS ALREADY SENT OR NOT 
		SELECT @SendEmail = cm.Email
			,@SendCandidateIDs = CM.CandidateID
		FROM CandidateMaster CM WITH (NOLOCK)
		INNER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.CandidateID = CM.CandidateID
		INNER JOIN EmailToCandidate ETC WITH (NOLOCK) ON ETC.EmailToCandidateID = ETXN.EmailToCandidateID
		WHERE ETC.RequirementID = @RequirementID
			AND CM.CandidateID = @CandidateID
			AND ETC.EmailSentTypeID = 7
		IF(@SendEmail IS NULL)
		BEGIN
			SELECT @RemainingSendEmail = cm.Email
				,@RemainingCandidateIDs = CM.CandidateID
			FROM CandidateMaster CM WITH (NOLOCK)
			WHERE CM.CandidateID = @CandidateID
		END
		

		SELECT RM.RequirementID
			,RM.RequirementCode
			,RM.ClientID
			,JTM.JobTitleText
			,rm.RequirementDuration
			,che.HiringEmailText AS RequirementMarketingNoteText
			,(CTM.CityName + ',' + SM.StateShortName + ',' + ZCM.ZIPCode) AS Location
			,@RemainingSendEmail AS RemainingSendEmail
			,@RemainingCandidateIDs AS RemainingCandidateIDs
			,@SendEmail AS SendEmail
			,@SendCandidateIDs AS SendCandidateIDs
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN ClientMAster CmM WITH (NOLOCK) ON CmM.ClientID = RM.ClientID
		LEFT OUTER JOIN ClientHiringEmail che WITH (NOLOCK) ON che.ClientID = CmM.ClientID
		LEFT OUTER JOIN RequirementMarketingNote RMN WITH (NOLOCK) ON RMN.RequirementID = rm.RequirementID
		INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = rm.JobTitleID
		LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
		LEFT OUTER JOIN AddressMaster AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
		LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCodeID = AD.ZIPCodeID
		LEFT OUTER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZCM.CityID
		LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CTM.StateID
		WHERE RM.RequirementID = @RequirementID
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

