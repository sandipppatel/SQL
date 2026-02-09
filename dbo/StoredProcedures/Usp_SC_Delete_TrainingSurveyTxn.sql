
-- =============================================
-- Author:		Aravindhan.R
-- Create date: 26-10-2021
-- Description:	Delete Training survey  
-- =============================================
CREATE PROCEDURE [Usp_SC_Delete_TrainingSurveyTxn] 
	
	@SurveyMasterId AS INT = 0
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
	    DELETE FROM SurveyMaster  WHERE SurveyMasterId = @SurveyMasterId;
		--DELETE FROM TrainingSurveyQuestion  WHERE TrainingSurveyQuestionId = @TrainingSurveyQuestionId;
		SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;

    
END

GO

