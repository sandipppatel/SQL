
CREATE PROCEDURE [Usp_GetAll_TenantMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 08-07-2021
-- Description: Get all tenant master list
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT [TenantMasterId]
			,[SiteName]
			,[FolderName]
      ,[Host]
      ,[Description]
      ,[CompanyId]
      ,[ClientId]
      ,[CountryId]
      ,[PrimaryColor]
      ,[SecondaryColor]
	  ,[CommunityClientId]
  FROM [dbo].[TenantMaster] WITH(NOLOCK)
  WHERE IsActive = 1
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

