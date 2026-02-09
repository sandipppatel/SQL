
--EXEC Usp_SC_supportProvider_I_Notification @UserID,69  -- Success case
--EXEC Usp_SC_supportProvider_I_Notification @UserID,70  -- Failed case
CREATE PROCEDURE[Usp_SC_supportProvider_I_Notification]
-- =======================================================
-- Author		: vishakha Thorave
-- Create date	: 23 AUG 2023
-- Description	: Add Notification
-- exec Usp_SC_supportProvider_I_Notification 12245,67
-- =======================================================
-- Add the parameters for the stored procedure here
 @UserID INT = 0, -- login member 
 @NotificationID INT = 0 ,-- requered notification type	
 @JobAlertID INT = 0,
 @Count INT = 0	
AS
BEGIN	
	  BEGIN TRY
          SET NOCOUNT ON;
				DECLARE @CreatedBy INT=0
			 		
				IF(@NotificationID=0)
					BEGIN
						select 0
					END	
			    IF(@NotificationID=69)--candidate Resume Upload status
					BEGIN
						--on successfull upload, send notification to support provider.
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([UserID],
								  [NotificationRequestDateTime],
								  [NotificationID]
								  )
							  VALUES
								 (@UserID,
								  GETDATE(),
								  69
								 );
				    END
				IF(@NotificationID=70)--candidate Resume Upload status
					BEGIN
						--on upload failed, send notification to support provider.
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([UserID],
								  [NotificationRequestDateTime],
								  [NotificationID]
								  )
							  VALUES
								 (@UserID,
								  GETDATE(),
								  70
								 );
				    END
				IF(@NotificationID=67)--when Alert found the jobs
					BEGIN
						--on event rejection send notification to event owner.
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([UserID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [JobAlertID],
								  [Count])
							  VALUES
								 (@UserID,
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

