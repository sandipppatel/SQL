

CREATE PROCEDURE [Usp_SC_GetAll_SurveyTypeMasterByTenantId]
-- =============================================
-- Author:		Ravisha
-- Create date: 07-Feb-2024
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
		WHERE TenantMasterId =  @TenantMasterId
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

