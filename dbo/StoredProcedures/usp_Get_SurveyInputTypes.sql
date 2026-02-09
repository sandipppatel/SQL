

CREATE PROCEDURE [usp_Get_SurveyInputTypes]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Get Single Record of dbo.SurveyInputTypes
-- Parameters	: Exec [usp_Get_SurveyInputTypes] @SurveyInputTypeID=1
						
-- =============================================
 -- Parameters for SurveyInputTypes Table
 @SurveyInputTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SurveyInputTypeID, 
  				SurveyInputTypeName
  		FROM dbo.SurveyInputTypes WITH(NOLOCK)
  		WHERE SurveyInputTypeID= @SurveyInputTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

