


CREATE PROCEDURE [usp_Get_Notification_Count]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 11-06-2018
-- Description	: Get the notification count
/*
	
*/
-- =============================================
	@UserID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		select (SELECT COUNT(0) FROM CloudNotification WITH(NOLOCK)	WHERE UserID=@UserID
				AND NotificationID NOT IN(14,15)
				AND NotificationRequestDateTime <= getdate() 
				AND cast(cast(NotificationRequestDateTime as varchar(12)) as datetime) = cast(getdate() as date)
				AND IsRead = 0 ) as TotalNotify
				
			,(SELECT COUNT(0)  FROM CloudNotification WITH(NOLOCK)	WHERE UserID=@UserID 
				AND NotificationID in(14,15)
				AND NotificationRequestDateTime <= getdate() 
				AND cast(cast(NotificationRequestDateTime as varchar(12)) as datetime) = cast(getdate() as date)
				AND IsRead = 0 
				)as ReviewNotify
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

