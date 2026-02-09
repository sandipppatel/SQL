
CREATE PROCEDURE [Usp_SC_supportProvider_UserReportToByProvider]                      
/*--------------------------------------------------------------                      
Author  : Aravindhan                   
Created On : 04-Nov-2024                
Description : Get  user based on providerID                     
Parameters : exec Usp_SC_supportProvider_UserReportToByProvider 32                     
---------------------------------------------------------------------*/                      
 @SupportProviderID INT = 0                                   
AS                        
BEGIN                      
 BEGIN TRY                      
 SET NOCOUNT ON                                                                                             
  SELECT                  
   TotalCount=COUNT(0) OVER(),                  
   U.DisplayUserName,                      
   U.UserEmail,                      
   U.UserID,                      
   R.RoleID,                      
   R.RoleName,                      
   U.IsActive,              
   ISNULL(UAT.StatusID ,0) as StatusID                
  FROM UserMaster U WITH (NOLOCK)                       
  inner join RoleMaster R WITH (NOLOCK)                       
   on U.RoleID = R.RoleID                     
  left join UserApprovalTxn UAT WITH (NOLOCK)                    
   on U.UserID = UAT.UserID          
   left join SupportProviderMaster spm WITH (NOLOCK)             
   on U.SupportProviderID = spm.SupportProviderID      
  WHERE U.SupportProviderID = @SupportProviderID                       
   and R.CompanyUserTypeID = 3  and (UAT.StatusID is null         
  or UAT.StatusID In (1,2,4))         
  ORDER BY U.UserID ASC                  
                
  SET NOCOUNT OFF        
      
 END TRY                      
 BEGIN CATCH                      
  EXEC uspErrorHandling                      
 END CATCH;                      
END

GO

