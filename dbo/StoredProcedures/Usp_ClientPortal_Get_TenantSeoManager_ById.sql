-- =============================================
-- Author:		Suchit Khunt
-- Create date: 19-11-2023
-- Description: Get	Tenant SEO  
-- EXEC Usp_ClientPortal_Get_TenantSeoManager_ById 1
-- =============================================
CREATE PROCEDURE [Usp_ClientPortal_Get_TenantSeoManager_ById]
@TenantMasterId AS INT,
@ClientMenuId AS INT
AS
BEGIN
	SELECT [TenantSeoManagerId]
      ,[TenantMasterId]
      ,[ClientMenuId]
      ,[RenderMetaTag]
      ,[MetaDescription]
      ,[MetaKeywords]
      ,[MetaCanonical]
      ,[MetaImagePath]
      ,[CreatedAt]
      ,[CreatedBy]
      ,[UpdatedAt]
      ,[UpdatedBy]
  FROM [dbo].[TenantSeoManager] WITH(NOLOCK) WHERE ClientMenuId = @ClientMenuId AND TenantMasterId = @TenantMasterId ;
END

GO

