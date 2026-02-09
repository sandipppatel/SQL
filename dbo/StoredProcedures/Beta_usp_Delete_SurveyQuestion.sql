CREATE PROCEDURE [Beta_usp_Delete_SurveyQuestion]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Delete dbo.SurveyQuestion
-- Parameters	: Exec [usp_Delete_SurveyQuestion] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)	
	
-- Modified BY: Sweta Rana	
-- Date : 2-11-2018
-- Reason : Add paremeter Company ID

-- =============================================
 -- Parameters for SurveyQuestion Table 
	@SurveyQuestionID INT = 0 ,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveyQuestion WITH(NOLOCK)
				WHERE SurveyQuestionID = @SurveyQuestionID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SurveyQuestionAction
			WHERE SurveyQuestionID = @SurveyQuestionID 

			DELETE
			FROM SurveyQuestion
			WHERE SurveyQuestionID = @SurveyQuestionID 
			AND CompanyID=@CompanyID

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

