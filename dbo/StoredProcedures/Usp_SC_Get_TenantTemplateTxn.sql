        
CREATE PROCEDURE [Usp_SC_Get_TenantTemplateTxn]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 23-07-2021        
-- EXEC Usp_SC_Get_TenantTemplateTxn 1        
-- History-------------------------------------        
/*        
 Name  Date  Description        
 Suchit  04-09-22 Tenant Layout Added      
 Suchit 10-07-24 TenantTemplateCategoryMasterId added    
 Suchit 20-08-24 ForInternalUser added  
*/        
-- =============================================        
@TenantTemplateTxnId AS INT = 0        
AS        
BEGIN        
SET NOCOUNT ON;        
 BEGIN TRY        
 SELECT TT.TenantTemplateTxnId        
      ,TT.TenantTemplateTypeId        
      ,TT.TenantMasterId        
      ,TT.Subject        
      ,TT.Body             
      ,TT.IsActive        
   ,TT.ForInternalUser  
   ,TT.Title        
   ,TT.TenantTemplateLayoutTxnId        
   ,TT.TenantTemplateCategoryMasterId      
   ,TL.Layout        
         
  FROM [dbo].[TenantTemplateTxn] TT WITH(NOLOCK)         
  LEFT JOIN TenantTemplateLayoutTxn TL WITH(NOLOCK)         
  ON TT.TenantTemplateLayoutTxnId = TL.TenantTemplateLayoutTxnId        
  WHERE TT.TenantTemplateTxnId = @TenantTemplateTxnId;        
           
 END TRY        
 BEGIN CATCH         
     EXEC uspErrorHandling;        
 END CATCH;        
SET NOCOUNT OFF;        
END

GO

