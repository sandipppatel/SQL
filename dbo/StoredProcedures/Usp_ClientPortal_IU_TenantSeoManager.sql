-- =============================================
-- Author:		Suchit Khunt
-- Create date: 19-11-2023
-- Description:	Tenant SEO Insert / Update
-- EXEC TenantSeoManager
-- =============================================
CREATE PROCEDURE [Usp_ClientPortal_IU_TenantSeoManager]
@TenantSeoManagerId AS INT, 
@TenantMasterId as int, 
@ClientMenuId as int, 
@RenderMetaTag as bit, 
@MetaDescription as nvarchar(max), 
@MetaKeywords as nvarchar(2000), 
@MetaCanonical as nvarchar(1000), 
@MetaImagePath as nvarchar(1000),  
@UserId as int 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	IF NOT EXISTS (SELECT TOP 1 * FROM TenantSeoManager WITH(NOLOCK) WHERE TenantSeoManagerId = @TenantSeoManagerId)
	BEGIN
		 INSERT INTO [dbo].[TenantSeoManager]
           ( [TenantMasterId]
           ,[ClientMenuId]
           ,[RenderMetaTag]
           ,[MetaDescription]
           ,[MetaKeywords]
           ,[MetaCanonical]
           ,[MetaImagePath]
           ,[CreatedAt]
           ,[CreatedBy])
		VALUES
           (@TenantMasterId,  
           @ClientMenuId,  
           @RenderMetaTag,  
           @MetaDescription, 
           @MetaKeywords,  
           @MetaCanonical,  
           @MetaImagePath,  
           GETDATE(),
           @UserId);

		   SET @TenantSeoManagerId = IDENT_CURRENT('TenantSeoManager');
	END
	ELSE
	BEGIN
		UPDATE [dbo].[TenantSeoManager]  SET
			   [TenantMasterId] = @TenantMasterId,
			   [ClientMenuId] = @ClientMenuId,
			   [RenderMetaTag] = @RenderMetaTag,
			   [MetaDescription] = @MetaDescription,
			   [MetaKeywords] = @MetaKeywords,
			   [MetaCanonical] = @MetaCanonical,
			   [MetaImagePath] = @MetaImagePath,
			   [UpdatedAt] =  GETDATE(),
			   [UpdatedBy] = @UserId
		WHERE TenantSeoManagerId = @TenantSeoManagerId;
	END 
		SELECT @TenantSeoManagerId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

