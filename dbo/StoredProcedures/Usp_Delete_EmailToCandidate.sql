

-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get Usp_Delete_EmailToCandidate
-- Parameters	:	Exec [Usp_Delete_EmailToCandidate]  1
-- =============================================
CREATE PROCEDURE [Usp_Delete_EmailToCandidate]
	@EmailToCandidateIDs varchar(2000)=null	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	DELETE FROM EmailNotificationToCandidate WHERE EmailToCandidateID IN(
		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))

		DELETE FROM EmailSendReceiveTxn WHERE EmailToCandidateTxnID IN(
			SELECT ETCT.EmailToCandidateTxnID 
				FROM EmailToCandidateTxn ETCT 
					INNER JOIN EmailSendReceiveTxn ESRT ON ETCT.EmailToCandidateTxnID = ESRT.EmailToCandidateTxnID		
				WHERE ETCT.EmailToCandidateID IN(
											SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))
											)

	
	DELETE FROM EmailToCandidateAttachment WHERE EmailToCandidateID IN(
		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))

	DELETE FROM EmailToCandidateBCC	WHERE EmailToCandidateID IN(
		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))

	

	DELETE FROM EmailToCandidateCC WHERE EmailToCandidateID IN(
		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))


	DELETE FROM EmailToCandidateTxn WHERE EmailToCandidateID IN(
		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))
				


--DELETE FROM EmailToCandidateBounceFlag WHERE EmailToCandidateID IN(
--		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))

--	DELETE FROM EmailToCandidateResendFlag WHERE EmailToCandidateID IN(
--		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))

--	DELETE FROM EmailToCandidateReadFlag WHERE EmailToCandidateID IN(
--		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))
		
	DELETE FROM  EmailToCandidate WHERE EmailToCandidateID IN(
		SELECT ITEM FROM DelimitedSplit8K(@EmailToCandidateIDs,','))
	
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

