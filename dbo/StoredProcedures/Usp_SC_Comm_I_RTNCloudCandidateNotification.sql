

CREATE PROCEDURE[Usp_SC_Comm_I_RTNCloudCandidateNotification]  
-- =======================================================  
-- Author  : vishakha thorave  
-- Create date : 19 JAN 2023  
-- Description : Add Notification  
-- exec Usp_SC_Comm_I_RTNCloudCandidateNotification 9310,58  
-- =======================================================  
-- Add the parameters for the stored procedure here  
 @CandidateID INT = 0, -- login member   
 @NotificationID INT = 0 ,-- requered notification type   
 @JobAlertID INT = 0,  
 @Count INT = 0  
AS  
BEGIN   
 BEGIN TRY  
       SET NOCOUNT ON;  
    DECLARE @CreatedBy INT=0  
    DECLARE @NotificationName VARCHAR (200) =NULL;  
  
    select  @NotificationName = NotificationName from NotificationNameMaster WITH(NOLOCK) where NotificationID = @NotificationID  
        
      
       IF(@NotificationName='Candidate Job Alert')--event participent is accept/decline/undecided  
     BEGIN  
      --on event rejection send notification to event owner.  
      INSERT INTO [dbo].[RTNCloudNotification]  
         ([CandidateID],  
          [NotificationRequestDateTime],  
          [NotificationID],  
          [JobAlertID],  
          [Count])  
         VALUES  
         (@CandidateID,  
          GETDATE(),  
          @NotificationID,  
          @JobAlertID,  
          @Count  
         );  
    END  
   END TRY  
  BEGIN CATCH     
   EXEC uspErrorHandling;  
  END CATCH;  
END

GO

