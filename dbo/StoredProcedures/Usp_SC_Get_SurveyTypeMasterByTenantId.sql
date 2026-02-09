

CREATE PROCEDURE [Usp_SC_Get_SurveyTypeMasterByTenantId]
-- =============================================
-- Author:		Aravindhan
-- Create date: 01-12-2021
-- Description: Get all survey Type by Tenant Id
-- Usp_Get_SurveyTypeMasterByTenantId 1
-- =============================================
@tenantMasterId As INT = 0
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
		FROM [SurveyTypeMaster] WITH(NOLOCK)
		WHERE IsActive = 1 and TenantMasterId =  @TenantMasterId
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

