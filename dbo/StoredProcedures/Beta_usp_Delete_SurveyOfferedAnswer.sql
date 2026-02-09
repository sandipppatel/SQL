

CREATE PROCEDURE [Beta_usp_Delete_SurveyOfferedAnswer]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Delete dbo.SurveyOfferedAnswer
-- Parameters	: Exec [usp_Delete_SurveyOfferedAnswer] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)	

--Modified BY : Sweta Rana
--Date : 4-11-2018
--Reason : Added the paremeter CompanyID					
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table 
	@SurveyOfferedAnswerID INT = 0,
	@CompanyID tinyint=1 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveyOfferedAnswer WITH(NOLOCK)
				WHERE SurveyOfferedAnswerID = @SurveyOfferedAnswerID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SurveyOfferedAnswer
			WHERE SurveyOfferedAnswerID = @SurveyOfferedAnswerID
			AND CompanyID=@CompanyID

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

