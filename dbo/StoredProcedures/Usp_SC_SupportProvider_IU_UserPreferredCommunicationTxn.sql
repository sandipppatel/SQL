
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_UserPreferredCommunicationTxn]  
-- =============================================  
-- Author:  Shilpa Kulkarni  
-- Create date: 24 JUL 2024  
-- Description: Update the user preffered communication for Provider setting page  
-- =============================================  
@UserID INT=0  
,@UserPreferredTxn TT_SC_UserPreferredCommunicationTxn READONLY  
 
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  IF (@UserID>0)  
   BEGIN  
      
     
    INSERT INTO UserPreferredCommunicationTxn(UserID,PreferredCommunicationID,IsEmail,IsSMS,IsBrowser,CompanyID)  
    SELECT @UserID,PreferredCommunicationID,IsEmail,IsSMS,IsBrowser,1  
    FROM @UserPreferredTxn  
    WHERE PreferredCommunicationID   
     NOT IN(SELECT PreferredCommunicationID FROM UserPreferredCommunicationTxn WITH(NOLOCK) WHERE UserID=@UserID)  
  
    UPDATE [dbo].UserPreferredCommunicationTxn  
      SET IsEmail = a.IsEmail  
       ,IsSMS = a.IsSMS  
       ,IsBrowser  = a.IsBrowser         
     FROM @UserPreferredTxn a  
      WHERE a.PreferredCommunicationID <> 0  AND a.PreferredCommunicationID IS NOT NULL  
       AND a.PreferredCommunicationID = UserPreferredCommunicationTxn.PreferredCommunicationID  
      AND UserID=@UserID  
   END  
  SELECT @UserID  
 END TRY  
 BEGIN CATCH       
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

