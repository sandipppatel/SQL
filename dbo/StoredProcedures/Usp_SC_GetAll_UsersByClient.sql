CREATE PROCEDURE[Usp_SC_GetAll_UsersByClient]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 23-04-2022    
-- Description: Get user list by clients    
-- EXEC Usp_SC_GetAll_UsersByClient 3, 6478      
 /*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                  Description  
1.         28-Oct-2025            Ravisha                    Add IsActive check for users  
----------------------------------------------------------------------------------------------------  
*/ --=============================================   
@ClientID AS INT = NULL,    
@LoggedInUserId AS INT = NULL    
AS    
BEGIN    
 SET NOCOUNT ON;    
 BEGIN TRY    
  SELECT DISTINCT  
   UM.UserID,    
   DisplayUserName,    
   UM.RoleID    
  FROM   
   ClientUserTxn CUT WITH(NOLOCK)    
   INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = CUT.UserID       
   INNER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK) ON CHMM.ClientHiringManagerID = CUT.ClientHiringManagerID    
   INNER JOIN RoleMaster RM WITH(NOLOCK) ON UM.RoleID = RM.RoleID     
  WHERE   
   CUT.ClientID = @ClientID   
   AND UM.IsActive = 1   
   AND CHMM.IsActive = 1   
   AND RM.CompanyUserTypeID = 2    
   AND ((@LoggedInUserId > 0 AND UM.UserID <> @LoggedInUserId) OR (@LoggedInUserId = 0 AND 1=1))    
  ORDER BY   
   DisplayUserName ASC    
 END TRY    
 BEGIN CATCH     
  EXEC uspErrorHandling;    
 END CATCH;    
 SET NOCOUNT OFF;    
END

GO

