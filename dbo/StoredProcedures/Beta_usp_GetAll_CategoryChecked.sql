CREATE PROCEDURE [Beta_usp_GetAll_CategoryChecked]  
 -- =============================================  
 -- Author  : Srishti Gaur  
 -- Create date : 03-Sept-2024   
 -- Description : Get All Record of dbo.CategoryMaster  on basis on selectedValue
 -- =============================================  
 @selectedValue INT= 0
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT CategoryID  
   ,CategoryName  
   ,COUNT(0) over() AS TotalCount  
  FROM CategoryMaster CM WITH(NOLOCK)
  WHERE CM.CategoryGroupID = @selectedValue ;  
 
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

