      
CREATE PROCEDURE[Usp_SC_GetAll_TenantDynamicContent]      
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 31-08-2024   
-- EXEC Usp_SC_GetAll_TenantDynamicContent
-- =============================================      
@TenantMasterId AS INT  = 0  
AS      
BEGIN      
 -- SET NOCOUNT ON added to prevent extra result sets from      
 -- interfering with SELECT statements.      
 SET NOCOUNT ON;      
      
 SELECT     
   tdc.TenantDynamicContentId    
  ,tdc.TenantMasterId    
  ,tdc.TenantDynamicContentType    
  ,tdc.DynamicContent     
  ,tdc.LinkID     
  ,tm.SiteName AS TenantMasterName  
 FROM TenantDynamicContent tdc  WITH(NOLOCK)   
 LEFT JOIN TenantMaster tm on tdc.TenantMasterId = tm.TenantMasterId  
 WHERE tdc.TenantMasterId = @TenantMasterId OR (@TenantMasterId = 0 AND 1=1);      
      
END

GO

