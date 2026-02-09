
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_UserPreferredCommunicationTxn]  
-- =============================================  
-- Author:  Shilpa  
-- Create date: 24 JUL 2024  
-- Description: Get all the candidate prefred communication for support provider setting page  
-- Exec [Usp_SC_SupportProvider_GetAll_UserPreferredCommunicationTxn] 12245,32  
-- =============================================  
@UserID INT = 0
 
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  SELECT   
    PCM.PreferredCommunicationID  
   ,PCM.PreferredCommunicationText  
   ,PCM.PreferredCommunicationDesc  
   ,UPCTxn.UserID  
   ,UPCTxn.IsEmail  
   ,UPCTxn.IsSMS  
   ,UPCTxn.IsBrowser  
  FROM PreferredCommunicationMaster PCM WITH(NOLOCK)  
  LEFT JOIN UserPreferredCommunicationTxn UPCTxn WITH(NOLOCK)  
   ON UPCTxn.PreferredCommunicationID=PCM.PreferredCommunicationID AND UPCTxn.UserID=@UserID     
 WHERE PCM.PreferredCommunicationID in (1,3,4)   
 END TRY  
 BEGIN CATCH       
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

