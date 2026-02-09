CREATE PROCEDURE [USP_AI_Get_CandidateHTMLResume]
-- =============================================
-- Author : Sunil Jadhav
-- Create date : 17-05-2024
-- Description : Get candidate HTML Resume 
-- exec dbo.[USP_AI_Get_CandidateHTMLResume]
-- ==============================================
--DECLARE
@CandidateID INT  = 0 
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

            Select 
				 DCR.CandidateID, DCR.HTMLResumeContent
            from  DisplayCandidateResume DCR WIth (NOLOCK) 
            WHERE DCR.CandidateID = @CandidateID
            


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

