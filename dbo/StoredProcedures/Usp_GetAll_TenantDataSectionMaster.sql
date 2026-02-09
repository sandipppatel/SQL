
CREATE PROCEDURE [Usp_GetAll_TenantDataSectionMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-07-2021
-- EXEC Usp_GetAll_TenantSectionMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [TenantDataSectionMasterId]
		  ,[Name]
		FROM [dbo].[TenantDataSectionMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

