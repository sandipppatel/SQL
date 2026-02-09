
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetActiveHeadCount]               
 /*              
 Author  : Haresh Kyada.              
 Created On : 12/05/2025   
 */             
          
 @CompanyID INT = 0              
   
AS              
BEGIN              
 BEGIN TRY              
  SET NOCOUNT ON;              
   SELECT ActiveHeadCount = COUNT(1)    
  FROM [dbo].[VW_ActiveHeadCount] s    
    WHERE S.CompanyID = @CompanyID
	   and  ((( s.CompanyID = 1 and EmploymentProjectStatusMasterID in (1,10,11) ))  
        OR (S.CompanyID  = 14 and EmploymentProjectStatusMasterID in (1,16)))  
      
	   
    
 SET NOCOUNT OFF              
 END TRY              
 BEGIN CATCH              
  EXEC uspErrorHandling              
 END CATCH;              
END

GO

