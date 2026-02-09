

CREATE PROCEDURE [Usp_SC_GetAll_SurveyMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 02-11-2021
-- Description: Get all survey master list
-- exec Usp_SurveyMaster 
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [SurveyMasterId]	 
			,[CompanyId]
			,[SurveyTypeMasterId]
			,[Name]
			,[Description]		
		FROM [dbo].[SurveyMaster] WITH(NOLOCK)
		WHERE IsActive = 1
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

