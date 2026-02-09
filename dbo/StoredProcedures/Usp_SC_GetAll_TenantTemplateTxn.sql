        
CREATE PROCEDURE [Usp_SC_GetAll_TenantTemplateTxn]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 23-07-2021        
-- EXEC Usp_SC_GetAll_TenantTemplateTxn 3        
-- History-------------------------------------        
/*        
 Name  Date  Description        
 Suchit  03-09-22 Tenant Layout Added        
 Suchit  03-09-22 Pagination Removed      
 Suchit 10-07-24 TenantTemplateCategoryMasterId added    
 Suchit 20-08-24 ForInternalUser added  
*/        
-- =============================================        
@TenantMasterId AS INT = 0         
AS        
BEGIN        
SET NOCOUNT ON;        
 BEGIN TRY        
           
  SELECT TT.TenantTemplateTxnId        
     ,TT.TenantTemplateTypeId        
     ,TT.TenantMasterId        
     ,TT.Subject        
     ,TT.Body             
     ,TT.Title        
     ,TT.IsActive        
     ,TT.TenantTemplateLayoutTxnId     
  ,TT.ForInternalUser  
     ,TTT.TypeName        
      
  ,TT.TenantTemplateCategoryMasterId      
  ,TTCM.CategoryName      
  ,TTCM.ModuleName      
      
     ,COUNT(0) OVER () AS TotalCount        
  FROM TenantTemplateTxn TT WITH(NOLOCK)        
  INNER JOIN TenantTemplateType TTT WITH(NOLOCK) ON TT.TenantTemplateTypeId = TTT.TenantTemplateTypeId       
  LEFT JOIN TenantTemplateCategoryMaster TTCM WITH(NOLOCK)      
 ON TT.TenantTemplateCategoryMasterId = TTCM.TenantTemplateCategoryMasterId      
  WHERE TT.TenantMasterId = @TenantMasterId AND TT.IsActive = 1        
  ORDER BY TT.TenantTemplateTxnId DESC        
           
 END TRY        
 BEGIN CATCH         
     EXEC uspErrorHandling;        
 END CATCH;        
SET NOCOUNT OFF;        
END

GO

