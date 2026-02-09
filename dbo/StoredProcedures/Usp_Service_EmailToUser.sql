




CREATE PROCEDURE [Usp_Service_EmailToUser]
/*
Author		:	Haresh
Updated On  :	14/03/2016
Description :	Usp_Service_EmailToUser
Parameters	:   Exec [Usp_Service_EmailToUser] 
*/	
AS
BEGIN
	BEGIN TRY
	
		SET NOCOUNT ON
		DECLARE @FirstRec INT

		--SELECT @FirstRec = (@PageNo - 1) * @PageSize
		Select  EmailNotificationToUserID
			 into #TempEmailNotificationToUserID
				FROM  EmailNotificationToUser  WITH(NOLOCK)
				WHERE IsMailSent=0 and MailAttempt < 1
				Order By SentDate DESC
				OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY
				OPTION(RECOMPILE);

		  UPDATE EmailNotificationToUser SET MailAttempt = MailAttempt + 1 
			 FROM #TempEmailNotificationToUserID 
			 WHERE EmailNotificationToUser.EmailNotificationToUserID = #TempEmailNotificationToUserID.EmailNotificationToUserID

		  SELECT EmailNotificationToUserID FROM #TempEmailNotificationToUserID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

