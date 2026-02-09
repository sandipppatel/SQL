    
    
CREATE PROCEDURE [Beta_usp_GetAll_UserByRoleAndEmployer]    
--=================================================================================    
-- Author  : Hrishikesh Nangare    
-- Create date : 10/1/2025    
-- Description :     
    
/*    
 EXEC Beta_usp_GetAll_UserByRoleAndEmployer     
 @CompanyID=1,    
 @RoleID= 58,    
 @ClientID = 110,     
 @UserID=2224    
    
*/    
-- =================================================================================    
    
@CompanyID TINYINT,    
@RoleID INT,    
@ClientID INT,    
@UserID INT    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  SELECT DISTINCT     
   UM.UserID,    
   DisplayUserName,    
   UM.RoleID,    
   RM.RoleName       
  FROM ClientUserTxn CUT    
  INNER JOIN UserMaster UM WITH (NOLOCK)       
  ON UM.UserID = CUT.UserID     
  INNER JOIN UserCompanyTxn uct WITH (NOLOCK)       
  ON um.UserID=uct.UserID          
  INNER JOIN RoleMaster RM WITH (NOLOCK)       
  ON RM.RoleID=UM.RoleID     
  WHERE     
   uct.CompanyID= @CompanyID     
   AND CUT.ClientID = @ClientID    
   AND UM.RoleID = @RoleID    
 END TRY    
 BEGIN CATCH     
  EXEC uspErrorHandling      
 END CATCH    
    
END

GO

