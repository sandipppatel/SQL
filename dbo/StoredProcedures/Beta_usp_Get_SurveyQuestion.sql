


CREATE PROCEDURE [Beta_usp_Get_SurveyQuestion]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Get Single Record of dbo.SurveyQuestion
-- Parameters	: Exec [usp_Get_SurveyQuestion] @SurveyQuestionID=1

--Modified: Sweta Rana
-- Date : 2-11-2018
--Reason : Add paramter CompanyID

--Modified Sweta Rana
-- 11-9-2019
--Reason : Added Paramter IsAttachment to Select Query
						
-- =============================================
 -- Parameters for SurveyQuestion Table
 @SurveyQuestionID int =0 ,
 @CompanyID tinyint = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SQ.SurveyQuestionID,
				SQ.SurveyInputTypeID, 
				SQ.QuestionText,
  				SQA.ActionID as SurveyActionID,
				SQ.IsAttachment
  		FROM dbo.SurveyQuestion SQ WITH(NOLOCK)
			INNER JOIN [dbo].[SurveyQuestionAction] SQA WITH(NOLOCK)
					ON SQ.SurveyQuestionID = SQA.SurveyQuestionID
  		WHERE SQ.SurveyQuestionID= @SurveyQuestionID AND SQ.CompanyID=@CompanyID
     
	SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

