
CREATE PROCEDURE[usp_SC_SupportProvider_GetAllClients]  
  
/*  
Author  : Shilpa Kulkarni
Updated NO  : 15 Aug 2024  
Description : get all clients which are nt already selected for Support Provider  
*/  
  
@SupportProviderID INT = NULL  
--@UserID    INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             IF @SupportProviderID = 0 OR @SupportProviderID IS NULL  
                 BEGIN  
                     SET @SupportProviderID = 0;  
                 END;  
        
             SELECT CM.ClientID,  CM.ClientName     FROM ClientMaster CM WITH (nolock)     WHERE CM.IsActive = 1  
                  AND ((@SupportProviderID <> 0 AND (CM.ClientID NOT IN (SELECT CLientID FROM ClientReferralTxn CRT1 WITH(NOLOCK)  
              WHERE CRT1.ReferredByCompanyID = @SupportProviderID))) OR (@SupportProviderID = 0 AND 1=1 ))  
    
             ORDER BY ClientName;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

