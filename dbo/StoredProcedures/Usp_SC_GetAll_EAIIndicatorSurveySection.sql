
-- =============================================
-- Author:		 Vishakha Thorave
-- Create date:  02-12-2021
-- Description:  Get all survey sections
-- EXEC command: EXEC Usp_SC_GetAll_EAIIndicatorSurveySection 1
-- =============================================
CREATE PROCEDURE [Usp_SC_GetAll_EAIIndicatorSurveySection]
@SurveyMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
			 [SurveySectionMasterId]	
			,[SurveyMasterId]
			,[SectionName]
			,[SortOrder]
			,[ImagePath]
			,[IsPaid]		
		  FROM [dbo].[SurveySectionMaster] WITH(NOLOCK)
		  WHERE SurveyMasterId = @SurveyMasterId order by SortOrder
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

