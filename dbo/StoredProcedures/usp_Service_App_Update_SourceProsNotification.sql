
CREATE PROCEDURE [usp_Service_App_Update_SourceProsNotification] 
/*
Author		 : Toseef Khilji
Updated On	 : 16 May 2024
Description	 : Update record of Sent notification.
Parameters	 : exec [usp_Service_App_Update_SourceProsNotification]
---Change History---
--Sr.No		Updated date		Updated By		             Description 
*/
--DECLARE
@RTNCloudNotificationID INT = 0,
@IsSend bit = 0,
@TalentChannelId INT = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= GETDATE()
		    
			 BEGIN
				Update RTNCloudNotification set IsSend = @IsSend , SendDatetime = @Time
				    WHERE RTNCloudNotificationID = @RTNCloudNotificationID
			 END

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

