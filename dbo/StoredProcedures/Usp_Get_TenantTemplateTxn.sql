
CREATE PROCEDURE [Usp_Get_TenantTemplateTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-07-2021
-- EXEC Usp_Get_TenantTemplateTxn 1
-- =============================================
@TenantTemplateTxnId AS INT = 0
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
  FROM [dbo].[TenantTemplateTxn] WITH(NOLOCK) WHERE TenantTemplateTxnId = @TenantTemplateTxnId;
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

