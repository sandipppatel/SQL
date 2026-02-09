

CREATE PROCEDURE [usp_Delete_SurveyQuestion]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Delete dbo.SurveyQuestion
-- Parameters	: Exec [usp_Delete_SurveyQuestion] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for SurveyQuestion Table 
	@SurveyQuestionID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveyQuestion WITH(NOLOCK)
				WHERE SurveyQuestionID = @SurveyQuestionID
				)
		BEGIN
			DELETE
			FROM SurveyQuestion
			WHERE SurveyQuestionID = @SurveyQuestionID

			SET @ID = @SurveyQuestionID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

