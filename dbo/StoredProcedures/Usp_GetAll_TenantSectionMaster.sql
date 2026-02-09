
CREATE PROCEDURE [Usp_GetAll_TenantSectionMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-07-2021
-- EXEC Usp_GetAll_TenantSectionMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	 SELECT [TenantSectionMasterId]
      ,[SectionName] 
      ,[SortIndex]
		FROM [dbo].[TenantSectionMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

