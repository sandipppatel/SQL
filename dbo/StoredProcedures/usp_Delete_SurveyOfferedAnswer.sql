

CREATE PROCEDURE [usp_Delete_SurveyOfferedAnswer]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Delete dbo.SurveyOfferedAnswer
-- Parameters	: Exec [usp_Delete_SurveyOfferedAnswer] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table 
	@SurveyOfferedAnswerID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveyOfferedAnswer WITH(NOLOCK)
				WHERE SurveyOfferedAnswerID = @SurveyOfferedAnswerID
				)
		BEGIN
			DELETE
			FROM SurveyOfferedAnswer
			WHERE SurveyOfferedAnswerID = @SurveyOfferedAnswerID

			SET @ID = @SurveyOfferedAnswerID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

