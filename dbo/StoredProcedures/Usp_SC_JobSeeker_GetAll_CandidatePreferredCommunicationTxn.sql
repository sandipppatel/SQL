

CREATE PROCEDURE [Usp_SC_JobSeeker_GetAll_CandidatePreferredCommunicationTxn]
-- =============================================
-- Author:		Hresh
-- Create date: 18 NOV 2022
-- Description: Get all the candidate prefred communication for Job seeker setting page
-- =============================================
@CandidateID INT
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			 PCM.PreferredCommunicationID
			,PCM.PreferredCommunicationText
			,PCM.PreferredCommunicationDesc
			,CMTxn.CandidateID
			,CMTxn.IsEmail
			,CMTxn.IsSMS
			,CMTxn.IsBrowser
		FROM PreferredCommunicationMaster PCM WITH(NOLOCK)
		LEFT JOIN CandidatePreferredCommunicationTxn CMTxn WITH(NOLOCK)
			ON CMTxn.PreferredCommunicationID=PCM.PreferredCommunicationID AND CMTxn.CandidateID=@CandidateID
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

