

CREATE PROCEDURE [Usp_SC_Get_SurveySectionMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 29-11-2021
-- Description: Get survey section master list for DropDown
-- =============================================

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
  FROM [SourceAbled].[dbo].[SurveySectionMaster] WITH(NOLOCK)
  WHERE [IsActive] = 1
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

