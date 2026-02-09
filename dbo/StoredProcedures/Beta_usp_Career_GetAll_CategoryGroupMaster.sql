CREATE PROCEDURE [Beta_usp_Career_GetAll_CategoryGroupMaster]  
 -- ============================================= 
 -- Author  : Srishti Gaur  
 -- Create date : 02-09-2024 
 -- Description : Get All Record of dbo.CategoryGroupMaster  
 -- Parameters : Exec [Beta_usp_GetAll_CategoryGroupMaster]   
 /*Parameters will pass soon*/  
 -- =============================================  
 -- Parameters for CategoryGroupMaster Table  
   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT CategoryGroupID  
   ,CategoryGroupName  
  FROM dbo.CategoryGroupMaster WITH (NOLOCK)  
  
  ORDER BY CategoryGroupName ASC     
  
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

