
CREATE PROCEDURE [Usp_Get_TenantTemplateMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-07-2021
-- EXEC Usp_GetAll_TenantTemplateMaster
-- =============================================
@TenantTemplateMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [TenantTemplateMasterId]
			,[TenantTemplateTypeId]
			,[Subject]
			,[Title]
			,[Body]			
			,[HashTags]
		FROM [dbo].[TenantTemplateMaster] WITH(NOLOCK)
		WHERE TenantTemplateMasterId = @TenantTemplateMasterId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

