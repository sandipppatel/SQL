
-- =============================================
-- Author:		Aravindhan.R
-- Create date: 11-10-2021
-- Description:	Delete Training survey Question 
-- =============================================
CREATE PROCEDURE [Usp_SC_Delete_TrainingSurveyQnTxn] 
@SurveyQuestionMasterId AS INT = 0
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
	    DELETE FROM SurveyAnswerMaster  WHERE SurveyQuestionMasterId = @SurveyQuestionMasterId;
		DELETE FROM SurveyQuestionMaster  WHERE SurveyQuestionMasterId = @SurveyQuestionMasterId;
		SELECT 1;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;

    
END

GO

