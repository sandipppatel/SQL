  
CREATE PROCEDURE[dbo].[Usp_SC_supportProvider_GetAllTeamMembers]                    
/*--------------------------------------------------------------                      
Author  : Shilpa Kulkarni                   
Created On : 15 May 2024                     
Description : Get All Team Members                      
Parameters : exec Usp_SC_supportProvider_GetAllTeamMembers 32 ,1,10                     
---------------------------------------------------------------------*/                      
 @SupportProviderID INT = 0                   
,@PageNo INT  = 0                 
,@PageSize INT=0                  
AS                        
BEGIN                      
 BEGIN TRY                      
 SET NOCOUNT ON                  
                  
 IF(@PageSize = 0)                  
 BEGIN                  
 SET @PageSize = 20                  
 END;             
              
 DECLARE @firstRecord INT;                  
 SET @firstRecord = (@pageNo - 1) * @pageSize;                  
                  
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
   and R.CompanyUserTypeID = 3  
  -- and (UAT.StatusID is null         
  --or UAT.StatusID In (1,2,4))         
  ORDER BY U.UserID ASC                  
  OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY                  
  OPTION(RECOMPILE);                
  SET NOCOUNT OFF        
      
 END TRY                      
 BEGIN CATCH                      
  EXEC uspErrorHandling                      
 END CATCH;                      
END

GO

