
  
  
  
CREATE PROCEDURE[USP_SC_User_ReportToByClientID]  
/*  
Author  : Aravindhan   
Updated NO  : 04-Nov-2024 
Description : Retrive the list of user for report to  
*/  
 @ClientID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SELECT UM.UserID,DisplayUserName,Um.RoleID,RM.RoleName FROM UserMaster UM WITH (NOLOCK)   
   INNER JOIN RoleMaster RM WITH (NOLOCK)   
    on RM.RoleID=um.RoleID 
   INNEr JOIN ClientUserTxn CTxn ON CTxn.UserID = UM.UserID
  WHERE um.IsActive=1 AND CTxn.ClientID=@ClientID     
  ORDER BY DisplayUserName ASC   
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

