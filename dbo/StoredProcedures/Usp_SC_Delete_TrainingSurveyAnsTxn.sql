


-- =============================================
-- Author:		Ravisha
-- Create date: 08-Feb-2024
-- Description:	Delete Training survey Answer 
-- =============================================
CREATE PROCEDURE [Usp_SC_Delete_TrainingSurveyAnsTxn] 	
@SurveyAnswerMasterId AS INT = 0
AS
BEGIN	
	SET NOCOUNT ON;
	BEGIN TRY	
		DELETE FROM SurveyAnswerMaster  WHERE SurveyAnswerMasterId = @SurveyAnswerMasterId;
		SELECT 1;
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
    
END

GO

