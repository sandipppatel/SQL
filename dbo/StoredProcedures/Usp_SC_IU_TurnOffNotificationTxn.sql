
CREATE PROCEDURE[Usp_SC_IU_TurnOffNotificationTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-01-2023
-- Description:	Turn off/on notification
-- =============================================
@NotificationKeyID AS INT = NULL,
@NotificationType AS INT = NULL,
@CommunityMemberID AS INT = NULL,
@IsTurnOff AS BIT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		IF NOT EXISTS (SELECT TOP 1
					*
				FROM TurnOffNotificationTxn WITH (NOLOCK)
				WHERE NotificationType = @NotificationType AND NotificationType = @NotificationType)
		BEGIN
			INSERT INTO [dbo].[TurnOffNotificationTxn] ([NotificationKeyID]
			, [NotificationType]
			, [CommunityMemberID]
			, [IsTurnOff])
				VALUES (@NotificationKeyID, @NotificationType, @CommunityMemberID, @IsTurnOff);
						
		END;
		ELSE
		BEGIN
			UPDATE TurnOffNotificationTxn
			SET NotificationKeyID = @NotificationKeyID
			   ,NotificationType = @NotificationType
			   ,IsTurnOff = @IsTurnOff
			WHERE NotificationType = @NotificationType AND NotificationType = @NotificationType; 
		END;
	
	SELECT @NotificationKeyID;	
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

