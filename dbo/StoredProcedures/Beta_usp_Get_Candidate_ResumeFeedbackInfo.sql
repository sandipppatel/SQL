CREATE PROCEDURE [Beta_usp_Get_Candidate_ResumeFeedbackInfo]
-- =============================================
-- Author :KRUTI TUR
-- Create date	: 06/10/2023
-- Description	: GET CANDIDATE RESUME FEEDBACK INFO
/*
	Parameters	: Exec [Beta_usp_Get_Candidate_ResumeFeedbackInfo] 1
*/
-- =============================================
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.                           13-Feb-2024					  Kruti Tur                     Added IsHelpful feedback - 10219
----------------------------------------------------------------------------------------------------
	@CandidateID INT = 0
	


AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT IsFeedbackHelpful,ResumeFeedback,FeedbackComments FROM CandidateResumeFeedbackHelpfulTxn where CandidateID  = @CandidateID
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0 ;
	END CATCH;
END

GO

