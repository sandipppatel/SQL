CREATE PROCEDURE [Usp_GetAll_TenantThemeDataTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 09-07-2021
-- Description:	Get All TenantDetailType
-- EXEC Usp_GetAll_TenantThemeDataTxn 3
-- =============================================
@TenantMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [TenantThemeDataTxnId]
      ,[TenantMasterId]
      ,[KeyName]
      ,[Value]
	  ,[IsCustom]
  FROM [dbo].[TenantThemeDataTxn] WITH(NOLOCK)
  WHERE TenantMasterId = @TenantMasterId
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

