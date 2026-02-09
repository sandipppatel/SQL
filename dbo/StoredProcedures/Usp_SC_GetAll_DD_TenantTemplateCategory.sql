  

CREATE PROCEDURE [Usp_SC_GetAll_DD_TenantTemplateCategory]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 20-062024  
-- =============================================  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
   SELECT   
    CAST(TenantTemplateCategoryMasterID AS NVARCHAR(10)) as value,   
    CategoryName + CASE WHEN ModuleName IS NOT NULL THEN ' (' ELSE '' END + ISNULL(ModuleName, '') + CASE WHEN ModuleName IS NOT NULL THEN ')' ELSE '' END AS text  
FROM   
    TenantTemplateCategoryMaster WITH(NOLOCK)  
  
END

GO

