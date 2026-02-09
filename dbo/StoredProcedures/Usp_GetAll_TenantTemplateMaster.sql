
CREATE PROCEDURE [Usp_GetAll_TenantTemplateMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-07-2021
-- EXEC Usp_GetAll_TenantTemplateMaster
-- =============================================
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
		FROM [dbo].[TenantTemplateMaster] WITH(NOLOCK);
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

