

CREATE PROCEDURE [Usp_SC_Get_SurveySectionMasterById]
-- =============================================
-- Author:		Aravindhan
-- Create date: 08-11-2021
-- Description: Get survey section master list by ID
-- =============================================
@SurveySectionMasterId AS INT = 0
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
			  ,[ImagePath]
			  ,[IsPaid]
			  ,[SortOrder]
		 FROM [SurveySectionMaster] WITH(NOLOCK)
		 WHERE SurveySectionMasterId = @SurveySectionMasterId
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

