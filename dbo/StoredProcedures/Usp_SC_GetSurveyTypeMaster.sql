
-- =============================================
-- Author:		Vishakha Thorave
-- Create date: 25-10-2021
-- Description: Get survey master 
-- EXEC command: exec Usp_SC_GetSurveyTypeMaster 1
-- =============================================
CREATE PROCEDURE [Usp_SC_GetSurveyTypeMaster]
@SurveyTypeMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT [SurveyMasterId]	 
			,[SurveyTypeMasterId]
			,[Name]
			,[Description]		
		  FROM [dbo].[SurveyMaster] WITH(NOLOCK)
		  WHERE SurveyTypeMasterId = @SurveyTypeMasterId
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

