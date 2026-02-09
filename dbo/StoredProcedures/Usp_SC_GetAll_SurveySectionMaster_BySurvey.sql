

CREATE PROCEDURE [Usp_SC_GetAll_SurveySectionMaster_BySurvey]
-- =============================================
-- Author:		Aravindhan
-- Create date: 03-11-2021
-- Description: Get all survey section master list
-- =============================================
@SurveyMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT [SurveySectionMasterId]
			,[SurveyMasterId]
			,[CompanyId]
			,[SectionName]
			,[IsActive]
			,[CreatedBy]
			,[CreatedDate]
			,[ModifyBy]
			,[ModifyDate]
			,[SortOrder]
			,[ImagePath]
			,[IsPaid]	
		FROM [SurveySectionMaster] WITH(NOLOCK)
		WHERE SurveyMasterId = @SurveyMasterId and IsActive = 1
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

