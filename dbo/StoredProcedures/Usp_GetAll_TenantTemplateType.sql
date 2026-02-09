
CREATE PROCEDURE [Usp_GetAll_TenantTemplateType]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-07-2021
-- EXEC Usp_GetAll_TenantTemplateType
-- =============================================
@TenantMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
 
SELECT [TenantTemplateTypeId]
      ,[TypeName]
  FROM [dbo].[TenantTemplateType] WITH(NOLOCK)
 


	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

