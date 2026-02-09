

CREATE PROCEDURE [Beta_usp_Delete_SurveySubOfferedAnswer]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 06-04-2019
-- Description	: Delete dbo.SurveySubOfferedAnswer
-- Parameters	: Exec [Beta_usp_Delete_SurveySubOfferedAnswer] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)					
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table 
	@SurveySubOfferedAnswerID INT = 0,
	@CompanyID tinyint=1 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveySubOfferAnswer WITH(NOLOCK)
				WHERE SurveySubOfferAnswerID = @SurveySubOfferedAnswerID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SurveySubOfferAnswer
			WHERE SurveySubOfferAnswerID = @SurveySubOfferedAnswerID
			AND CompanyID=@CompanyID

			SET @ID = @SurveySubOfferedAnswerID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

