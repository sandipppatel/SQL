
CREATE PROCEDURE [Usp_Get_TenantSectionMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-07-2021
-- EXEC Usp_Get_TenantSectionMaster 1
-- =============================================
@TenantSectionMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	 SELECT TOP 1  [TenantSectionMasterId]
      ,[SectionName]
      ,[SectionContent]
      ,[SortIndex]
		FROM [dbo].[TenantSectionMaster] WITH(NOLOCK)
		WHERE TenantSectionMasterId = @TenantSectionMasterId
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

