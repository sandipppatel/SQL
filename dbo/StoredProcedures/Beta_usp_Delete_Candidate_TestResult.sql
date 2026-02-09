
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 28/11/2017
	-- Description	: Delete CandidateTestResult for Candidate
	-- Parameters	:	
-- =============================================
CREATE PROCEDURE [Beta_usp_Delete_Candidate_TestResult]
	-- Add the parameters for the stored procedure here		
@CandidateTestID int=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
 		DELETE [dbo].[CandidateTestResult]  WHERE CandidateTestID=@CandidateTestID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

