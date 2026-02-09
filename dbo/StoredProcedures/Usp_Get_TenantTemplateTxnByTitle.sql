
CREATE PROCEDURE [Usp_Get_TenantTemplateTxnByTitle]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 13-08-2021 
-- EXEC Usp_Get_TenantTemplateTxnByTitle 3, 'Jobseeker Register'
-- =============================================
@TenantMasterId AS INT = 0,
@TenantTemplateTypeId AS INT = 0,
@Title AS NVARCHAR(128) = ''

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [TenantTemplateTxnId]
      ,[TenantTemplateTypeId]
      ,[TenantMasterId]
      ,[Subject]
      ,[Body]
      ,[HashTags]
      ,[IsActive]
	  ,[Title]
  FROM [dbo].[TenantTemplateTxn] WITH(NOLOCK) WHERE TenantTemplateTypeId = @TenantTemplateTypeId AND TenantMasterId = @TenantMasterId AND Title = @Title;
		SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

