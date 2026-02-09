CREATE PROCEDURE [Usp_Service_Update_Replica_EmailToCandidate]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 11-02-2016
	-- Description	: DEL Replica_EmailToCandidate AFTER SEND MAIL SUCCESS
	--Parameters	: Exec [Usp_Delete_Replica_EmailToCandidate] 2
	-- =============================================
	@EmailToCandidateID INT = 0
AS
BEGIN
	BEGIN TRY
			UPDATE Replica_EmailToCandidate SET IsMailSent=1 WHERE EmailToCandidateID=@EmailToCandidateID				
			
			
			--Insert into Replica_EmailToCandidate_EmailSendTest(EmailToCandidateID,[EmailEntryDate], [EmailSentDate])
			--	Values(
			--	@EmailToCandidateID, 
			--	(Select [EmailSentDate] from EmailToCandidate WITH(NOLOCK) Where EmailToCandidateID = @EmailToCandidateID),
			--	GETDATE())
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

