
CREATE PROCEDURE [Beta_usp_GetAll_CandidateResumeFeedback]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 26-09-2023
	-- Description	: Get All Record of dbo.CandidateResumeFeedback
	--Parameters	: Exec [Beta_usp_GetAll_CandidateResumeFeedback] 
	-- =============================================
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
SELECT ResumeFeedbackID	,ReasonForFeedback FROM CandidateResumeFeedback WITH (NOLOCK) ORDER BY ReasonForFeedback ASC;
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling  
	END CATCH;
END

GO

