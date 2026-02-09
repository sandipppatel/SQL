

CREATE PROCEDURE [Beta_usp_Get_SurveyOfferedAnswer]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Get Single Record of dbo.SurveyOfferedAnswer
-- Parameters	: Exec [usp_Get_SurveyOfferedAnswer] @SurveyOfferedAnswerID=1
	
-- Modified : Sweta Rana
--Date : 2-11-2018
-- Reason : Add paramter CompanyID					
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table
 @SurveyOfferedAnswerID int =0 ,
 @CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SurveyOfferedAnswerID,
				SurveyQuestionID, 
  				OfferedAnswerText
  		FROM dbo.SurveyOfferedAnswer WITH(NOLOCK)
  		WHERE SurveyOfferedAnswerID= @SurveyOfferedAnswerID and CompanyID=@CompanyID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

