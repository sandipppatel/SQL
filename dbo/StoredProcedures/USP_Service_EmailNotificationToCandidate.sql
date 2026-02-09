
CREATE PROCEDURE [dbo].[USP_Service_EmailNotificationToCandidate]
@EmailToCandidateID int = 0
as
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	IF not exists(SElect 1 from EmailNotificationToCandidate Where EmailToCandidateID = @EmailToCandidateID)
	BEGIN
		Insert into EmailNotificationToCandidate(---ENCID,
							EmailToCandidateID,ActualSendDatetime,IsEmailSent)
		values(	@EmailToCandidateID, GETDATE(), 1)

	END


	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

