

CREATE PROCEDURE [Usp_SC_GetAll_SurveyTypeMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 26-11-2021
-- Description: Get all survey Type master list
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
			 [SurveyTypeMasterId] 
			,[TenantMasterId]
			,[CompanyId] 
			,[SurveyTypeName]
			,[IsActive] 
			,[CreatedBy]
			,[CreatedDate]
			,[ModifyBy] 
			,[ModifyDate] 	
		FROM [dbo].[SurveyTypeMaster] WITH(NOLOCK)
		WHERE IsActive = 1
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

