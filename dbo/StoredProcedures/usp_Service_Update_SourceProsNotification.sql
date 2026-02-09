
CREATE PROCEDURE [usp_Service_Update_SourceProsNotification] 
/*
Author		 : Sandip Patel
Updated On	 : 11/07/2017
Description	 : Update record of Sent notification.
Parameters	 : exec [usp_Service_Update_SourceProsNotification]
---Change History---
--Sr.No		Updated date		Updated By		             Description 
-- 1.		 15 May 2024          Toseef                  @TalentChannelId added
*/
--DECLARE
@CloudNotificationID INT = 0,
@IsSend bit = 0,
@TalentChannelId INT = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= GETDATE()
		    
             
			 
              IF @CloudNotificationID % 2 = 1
			 BEGIN
				Update CloudNotification set IsSend = @IsSend , SendDatetime = @Time
				    WHERE CloudNotificationID = @CloudNotificationID
			 END
			ELSE
			 BEGIN
				Update RTNCloudNotification set IsSend = @IsSend , SendDatetime = @Time
				    WHERE RTNCloudNotificationID = @CloudNotificationID
			 END


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

