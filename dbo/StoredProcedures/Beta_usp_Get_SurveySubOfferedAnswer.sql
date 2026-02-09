

CREATE PROCEDURE [Beta_usp_Get_SurveySubOfferedAnswer]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 4-6-2019
-- Description	: Get Single Record of dbo.SurveySubOfferedAnswer
-- Parameters	: Exec [Beta_usp_Get_SurveySubOfferedAnswer] @SurveySubOfferedAnswerID=1			
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table
 @SurveySubOfferedAnswerID int =0 ,
 @CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT
		SSOA.SurveySubOfferAnswerID,
		SSOA.SurveySubOfferAnswerText as SubOfferedAnswerText,
		SOA.OfferedAnswerText,
		SSOA.SurveyInputTypeID,
		SI.SurveyInputTypeName
  		FROM SurveySubOfferAnswer SSOA WITH(NOLOCK)
		JOIN SurveyOfferedAnswer SOA WITH(NOLOCK)		
		ON SSOA.SurveySubOfferAnswerID=SOA.SurveyOfferedAnswerID
		JOIN SurveyInputTypes SI WITH(NOLOCK)
		ON SSOA.SurveyInputTypeID=SI.SurveyInputTypeID
  		WHERE SurveySubOfferAnswerID= @SurveySubOfferedAnswerID and SSOA.CompanyID=@CompanyID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

