      
 
CREATE PROCEDURE [dbo].[Usp_SC_Comm_Get_UserByEmail]  
-- =============================================  
-- Author  :   Suchit Khunt  
-- Create date : 25-03-2022  
-- Description :   get GetUserLogin to Login in to the system  
-- Parameters : Exec Usp_SC_Comm_Get_UserByEmail 'haresh@datacure.com', 0  
-- =============================================  
/* History  
Name  Date  Description  
Suchit  16-08-22 Password field added  
*/  
-- Add the parameters for the stored procedure here   
@UserEmail VARCHAR(255) = NULL,  
@ClientID  INT          = 0  
AS  
     BEGIN  
         BEGIN TRY    
    SELECT TOP 1   
      um.UserID,  
      um.DisplayUserName,  
      Um.IsActive,  
      um.UserEmail,   
      um.WorkPhone AS PhoneNumber,  
      um.Password,  
      CUTxn.ClientID,  
      cm.ClientName,  
      UPT.ValueText AS HomePagePref,  
      AD.FullAddress AS FullAddress,  
      rm.RoleID,  
      rm.RoleName,  
      rm.CompanyUserTypeID  
     FROM UserMaster um WITH(NOLOCK)   
      LEFT JOIN ClientUserTxn CUTxn WITH(NOLOCK) ON um.UserID = CUTxn.UserID  
      LEFT JOIN ClientMaster Cm WITH(NOLOCK) ON CUTxn.ClientID = cm.ClientID  
      INNER JOIN RoleMaster rm WITH(NOLOCK) ON um.RoleID = rm.RoleID  
      LEFT JOIN UserPreferenceTxn UPT  WITH(NOLOCK) ON um.UserID = UPT.UserID and UPT.KeyText = 'HomePagePreference'  
      LEFT JOIN clientaddresstxn CA WITH(NOLOCK) on CA.ClientID =CM.ClientID  
      LEFT JOIN [vw_SC_AddressDetail] AD WITH(NOLOCK)on CA.AddressID=AD.AddressID    
     WHERE UserEmail = @userEmail    
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

