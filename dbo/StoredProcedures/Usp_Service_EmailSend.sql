CREATE PROCEDURE [Usp_Service_EmailSend]
/*
Author		:	Haresh
Updated On  :	19/08/2015
Description :	Search Email ID Wise Email Send...........
Parameters	:   Exec [Usp_Service_EmailSend] 4   ----2258454 ,  2258464, 2258474, 2258484, 2258494, 2258504

Changed History:
SrNo	Changed Date		Changed By				DESC
1		11-July-2023		Sandip Patel.			Add Logic for updating the mailattemp field using temp table. Reason is that, Candidate did not get more than 1 emails. In Meeting Pradeepji,Hareshbhai,Shailesh, Bhavesh and Sandip.
*/
--DECLARE
	@Flag TINYINT = 0	
AS
BEGIN
	BEGIN TRY
	
		SET NOCOUNT ON
		
		Select EC.EmailToCandidateID INTO #EmailS
				FROM  Replica_EmailToCandidate EC WITH(NOLOCK)
				WHERE EC.EmailToCandidateID % 10 = @Flag and ec.IsMailSent=0 and ec.MailAttempt < 1
			 ORDER BY  CASE WHEN EMAILSENTTYPEID <> 2 THEN 0
										  ELSE 1 END ASC, 
				 EC.EmailToCandidateID  ASC
			OFFSET 0 ROWS FETCH NEXT 2 ROWS ONLY
			OPTION (RECOMPILE);

			UPDATE Replica_EmailToCandidate SET MailAttempt = MailAttempt + 1 
			 FROM #EmailS 
			 WHERE Replica_EmailToCandidate.EmailToCandidateID = #EmailS.EmailToCandidateID

		  SELECT EmailToCandidateID FROM #EmailS

		  DROP TABLE #EmailS




		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

