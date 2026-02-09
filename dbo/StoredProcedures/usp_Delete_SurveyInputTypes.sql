

CREATE PROCEDURE [usp_Delete_SurveyInputTypes]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Delete dbo.SurveyInputTypes
-- Parameters	: Exec [usp_Delete_SurveyInputTypes] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for SurveyInputTypes Table 
	@SurveyInputTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveyInputTypes WITH(NOLOCK)
				WHERE SurveyInputTypeID = @SurveyInputTypeID
				)
		BEGIN
			DELETE
			FROM SurveyInputTypes
			WHERE SurveyInputTypeID = @SurveyInputTypeID

			SET @ID = @SurveyInputTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

