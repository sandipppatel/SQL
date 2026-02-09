CREATE PROCEDURE [Beta_usp_GetAll_HighestDegree] 
-- Author  : Sweta Rana  
-- CreatedOn : 18-6-2019  
-- Description : Get All Highest Degree  
-- Parameters : EXEC  [dbo].[Beta_usp_GetAll_HighestDegree]   
--   
@CompanyID Tinyint     
AS  
BEGIN  
 BEGIN TRY  
      
  SET NOCOUNT ON   
  
  Select HighestDegreeID,HighestDegree,CompanyID FROM HighestDegreeMaster WITH(NOLOCK)  
  where CompanyID=@CompanyID  ORDER BY HighestDegree ASC
  
 SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

