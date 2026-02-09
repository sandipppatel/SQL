CREATE PROCEDURE [dbo].[Beta_usp_User_ReportTo]  
/*  
Author  : Haresh   
Updated NO  : 09/14/2017  
Description : Retrive the list of user for report to  
/*        
| Sr. No. | Changed By		| Changed Date | Description
| 1       | Vaibhavi Raval	| 06-Jun-2025  | Added condition to bring only Rangam Users for reporting: RM.CompanyUserTypeID = 1
*/
*/  
 @CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SELECT UM.UserID,DisplayUserName,Um.RoleID,RM.RoleName FROM UserMaster UM WITH (NOLOCK)   
   INNER JOIN RoleMaster RM WITH (NOLOCK)   
    on RM.RoleID=um.RoleID  
  WHERE um.IsActive=1 AND um.CompanyID=@CompanyID    
  AND RM.CompanyUserTypeID = 1
  ORDER BY DisplayUserName ASC   
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

