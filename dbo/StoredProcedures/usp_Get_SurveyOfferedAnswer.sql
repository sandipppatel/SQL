

CREATE PROCEDURE [usp_Get_SurveyOfferedAnswer]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Get Single Record of dbo.SurveyOfferedAnswer
-- Parameters	: Exec [usp_Get_SurveyOfferedAnswer] @SurveyOfferedAnswerID=1
						
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table
 @SurveyOfferedAnswerID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SurveyOfferedAnswerID,
				SurveyQuestionID, 
  				OfferedAnswerText
  		FROM dbo.SurveyOfferedAnswer WITH(NOLOCK)
  		WHERE SurveyOfferedAnswerID= @SurveyOfferedAnswerID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

