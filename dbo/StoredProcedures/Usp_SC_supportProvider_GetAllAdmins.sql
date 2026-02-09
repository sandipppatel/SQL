
CREATE PROCEDURE [Usp_SC_supportProvider_GetAllAdmins]                       
/*--------------------------------------------------------------                       
Author  :Shilpa Kulkarni                   
Created On : 19-Jun-2024                      
Description : Get All Admin Users                       
Parameters : exec Usp_SC_supportProvider_GetAllAdmins 'Animate Consulting'   
select * from SupportProvidermaster where SupportProviderid = 32 
---------------------------------------------------------------------*/                       
@SupportProviderName VARCHAR(250) = NULL                    
                 
AS                         
BEGIN                       
 BEGIN TRY                       
  SET NOCOUNT ON      
   
  DECLARE @SupportProviderID INT = 0;  
  SELECT @SupportProviderID = SupportProviderID FROM SupportProviderMaster WHERE SupportProviderName = @SupportProviderName 
     SELECT                         
      UM.DisplayUserName,                       
      UM.UserEmail,                       
      UM.UserID,   
      UM.IsActive,   
      RM.RoleID,                       
      RM.RoleName                                                        
      FROM UserMaster UM WITH (NOLOCK)                        
      INNER JOIN RoleMaster RM WITH (NOLOCK)                        
		ON UM.RoleID = RM.RoleID                      
      LEFT JOIN UserApprovalTxn UAT WITH (NOLOCK)                     
		ON UM.UserID = UAT.UserID                      
      WHERE UM.SupportProviderID = @SupportProviderID    
      AND RM.CompanyUserTypeID = 3    
      AND RM.Roleid = 14   
      AND UM.IsActive = 1   
    ORDER BY UM.UserID ASC                     
  OPTION(RECOMPILE);                 
     SET NOCOUNT OFF         
         
 END TRY                       
  BEGIN CATCH                       
   EXEC uspErrorHandling                       
  END CATCH;                       
END

GO

