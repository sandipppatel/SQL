
CREATE PROCEDURE  [Usp_SC_JobSeeker_Delete_VideoResumeTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19 SEPT 2022
-- Description	: Delete  candidate Video Resume Txn
-- =============================================
@CandidateVideoResumeTxnID INT = 0,
@CandidateID INT = 0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		DELETE FROM CandidateVideoResumeTxn 
		WHERE CandidateVideoResumeTxnID=@CandidateVideoResumeTxnID
		AND CandidateID = @CandidateID
			
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

