

CREATE PROCEDURE [Usp_SC_Get_SurveyMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 26-10-2021
-- Description: Get all survey master list by ID
-- =============================================
@SurveyMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [SurveyMasterId]	 
			,[SurveyTypeMasterId]
			,[Name]
			,[Description]	
			,[IsActive]	
		FROM [dbo].[SurveyMaster] WITH(NOLOCK)
		WHERE SurveyMasterId = @SurveyMasterId
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

