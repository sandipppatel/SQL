CREATE PROCEDURE [Usp_ClientPortal_Get_TenantSeoManager_ByPage]     
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 19-11-2023      
-- Description: Get Tenant SEO        
-- EXEC Usp_ClientPortal_Get_TenantSeoManager_ByPage 'Home', 'JobProvidersContactUs', null, 11      
-- ============================================= 
-- Change History 
-- Srno			ChangedDate		ChangedBy			DESC
-- 1		18 Jun 2025		Sandip Patel		Add Code for Errorhandling 

@Controller AS NVARCHAR(64),      
@Action AS NVARCHAR(64),    
@Area AS NVARCHAR(128),    
@TenantMasterId AS INT    
AS      
BEGIN      
     
	BEGIN TRY
	SELECT     
		TSM.TenantSeoManagerId,      
		TSM.TenantMasterId,      
		TSM.ClientMenuId,      
		TSM.RenderMetaTag,      
		TSM.MetaDescription,      
		TSM.MetaKeywords,      
		TSM.MetaCanonical,      
		TSM.MetaImagePath,      
		TSM.CreatedAt,      
		TSM.CreatedBy,      
		TSM.UpdatedAt,      
		TSM.UpdatedBy      
	FROM     
		TenantSeoManager TSM WITH(NOLOCK)      
	INNER JOIN     
		ClientMenu CM WITH(NOLOCK) ON TSM.ClientMenuId = CM.ClientMenuId      
	WHERE     
		CM.Controller = @Controller     
		AND CM.Action = @Action    
		AND (@Area IS NULL OR @Area = '' OR CM.AreaName = @Area)    
		AND TSM.TenantMasterId = @TenantMasterId;    
    
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END	CATCH

END

GO

