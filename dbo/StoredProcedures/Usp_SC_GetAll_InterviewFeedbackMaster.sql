
CREATE PROCEDURE [Usp_SC_GetAll_InterviewFeedbackMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/06/2022
-- Description	: Get all interview feedback  master list based on interview round
-- EXEC Usp_SC_GetAll_InterviewFeedbackMaster
-- =============================================
@InterviewRound INT=0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  
		SELECT InterviewFeedbackID	
			,QuestionText	
			,QuestionType	
			,InterviewRound	
			,IsActive	
			,CreatedBy	
			,CreatedDate
		FROM InterviewFeedbackMaster WITH(NOLOCK) 
		WHERE InterviewRound=@InterviewRound
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

