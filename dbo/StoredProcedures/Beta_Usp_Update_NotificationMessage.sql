
CREATE PROCEDURE [Beta_Usp_Update_NotificationMessage]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 19 - SEP - 2018
	-- Description	: Update Read flag for individual 
	--Parameters	: Exec [Beta_Usp_Update_NotificationMessage] 	
	-- =============================================
	@CompanyID TINYINT = 1,
	@CloudNotificationID int = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		UPDATE CloudNotification 
		SET IsRead = 1
		WHERE CloudNotificationID = @CloudNotificationID
		AND CompanyID = @CompanyID

		SELECT @CloudNotificationID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

