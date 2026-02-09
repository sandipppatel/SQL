

CREATE PROCEDURE [usp_Get_SurveyQuestion]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Get Single Record of dbo.SurveyQuestion
-- Parameters	: Exec [usp_Get_SurveyQuestion] @SurveyQuestionID=1
						
-- =============================================
 -- Parameters for SurveyQuestion Table
 @SurveyQuestionID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SQ.SurveyQuestionID,
				SQ.SurveyInputTypeID, 
				SQ.QuestionText,
  				SQA.ActionID as SurveyActionID
  		FROM dbo.SurveyQuestion SQ WITH(NOLOCK)
			INNER JOIN [dbo].[SurveyQuestionAction] SQA WITH(NOLOCK)
					ON SQ.SurveyQuestionID = SQA.SurveyQuestionID
  		WHERE SQ.SurveyQuestionID= @SurveyQuestionID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

