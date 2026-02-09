

CREATE PROCEDURE [Usp_Get_EmailToNotificationToUserExpiryLinkTime]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 13-10-2016
-- Description	: Get EmailNotificationToUser for check expire time
-- 	Parameters	: Exec [Usp_Get_EmailToNotificationToUserExpiryLinkTime] 1047
-- =============================================
@EmailNotificationToUserID INT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		select DATEDIFF(minute,SentDate,getdate()) as MinuteDiff 
		from EmailNotificationToUser where EmailNotificationToUserID=@EmailNotificationToUserID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

