
                           
 CREATE PROCEDURE[Usp_SC_SupportProvider_IU_DeleteContactDetails]          
-- =============================================                              
-- Author  : Ravisha Joshi                            
-- Create date : 07-Oct-2024                              
-- Description : Get all organization details by SupportProviderID                  
-- =============================================                   
@UserID VARCHAR(200) = 0,  
@SupportProviderID INT = 0,  
@CreatedOrModifiedID INT = 0  
AS                              
BEGIN                                      
 BEGIN TRY                                   
  SET NOCOUNT ON;                
              
 IF (@SupportProviderID > 0)  
 BEGIN  
  IF(@UserID IS NOT NULL AND @UserID <> '')  
  BEGIN  
   UPDATE SupportProviderContactTxn   
      SET IsActive = 0,  
       ModifiedBy = @CreatedOrModifiedID,  
       ModifiedDate = GETDATE()  
    WHERE UserID = @UserID  
  
   UPDATE UserMaster  
      SET IsActive = 0,  
       ModifiedDate = GETDATE()  
    WHERE UserID = @UserID
  
    SELECT 1;  
  END  
 END  
  
  SET NOCOUNT OFF;                              
 END TRY                                   
 BEGIN CATCH                                   
 IF @@TRANCOUNT > 0                                   
 BEGIN                                   
 ROLLBACK TRANSACTION;                                   
 END;                                   
 EXEC dbo.Usperrorhandling;                                   
 END CATCH;                                   
END;

GO

