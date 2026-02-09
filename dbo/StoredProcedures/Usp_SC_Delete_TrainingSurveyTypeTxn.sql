

-- =============================================
-- Author:		Ravisha
-- Create date: 07-Feb-2024
-- Description:	Delete Training survey Type
-- =============================================
CREATE PROCEDURE [Usp_SC_Delete_TrainingSurveyTypeTxn] 
	
	@SurveyTypeMasterId AS INT = 0
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
	    DELETE FROM SurveyTypeMaster  WHERE SurveyTypeMasterId = @SurveyTypeMasterId;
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

