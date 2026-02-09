

CREATE PROCEDURE [Usp_Update_NotificationMessage]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 03 - July - 2018
	-- Description	: Update Read flag for individual 
	--Parameters	: Exec [Usp_Update_NotificationMessage] 	
	-- =============================================
	@CloudNotificationID int = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Update CloudNotification Set IsRead = 1
		Where CloudNotificationID = @CloudNotificationID

		SELECT @CloudNotificationID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

