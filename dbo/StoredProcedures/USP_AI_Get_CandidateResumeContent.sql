
CREATE PROCEDURE [USP_AI_Get_CandidateResumeContent]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 22-08-2024
-- Description : Get candidate Resume Content
-- exec dbo.[USP_AI_Get_CandidateResumeContent]@CandidateID=2655798
-- ==============================================
--DECLARE
@CandidateID INT =NULL

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
     SELECT cm.CandidateID, 
	      cm.FirstName, 
		  cm.LastName, 
		  dcr.HTMLResumeContent 
     FROM CandidateMaster AS cm  WIth (NOLOCK) 
     INNER JOIN DisplayCandidateResume AS dcr  WIth (NOLOCK) ON dcr.CandidateID = cm.CandidateID 
	 WHERE cm.CandidateID = @CandidateID

SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

