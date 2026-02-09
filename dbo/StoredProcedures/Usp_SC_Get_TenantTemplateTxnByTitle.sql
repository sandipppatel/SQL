    
CREATE PROCEDURE [Usp_SC_Get_TenantTemplateTxnByTitle]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 13-08-2021     
-- EXEC Usp_SC_Get_TenantTemplateTxnByTitle 3,1,  'Jobseeker Register'    
-- History-------------------------------------    
/*    
 Name  Date  Description    
 Suchit  04-09-22 Tenant Layout Added    
 Suchit 20-08-24 ForInternalUser added  
*/    
-- =============================================    
@TenantMasterId AS INT = 0,    
@TenantTemplateTypeId AS INT = 0,    
@Title AS NVARCHAR(128) = ''    
    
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
   ,TL.Layout       
  FROM [dbo].[TenantTemplateTxn] TT WITH(NOLOCK)     
  LEFT JOIN TenantTemplateLayoutTxn TL WITH(NOLOCK)     
  ON TT.TenantTemplateLayoutTxnId = TL.TenantTemplateLayoutTxnId    
  WHERE TT.TenantTemplateTypeId = @TenantTemplateTypeId AND TT.TenantMasterId = @TenantMasterId AND TT.Title = @Title;    
 END TRY    
 BEGIN CATCH     
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

