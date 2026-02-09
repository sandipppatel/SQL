

CREATE PROCEDURE  [Usp_SC_JobSeeker_GetAll_VideoResumeTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19 SEPT 2022
-- Description	: GetAll  candidate Video Resume Txn
-- =============================================
@CandidateID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		SELECT CandidateVideoResumeTxnID
			,CandidateID
			,VideoUrl
		FROM CandidateVideoResumeTxn CVRT WITH(NOLOCK)
		WHERE CVRT.CandidateID=@CandidateID
			
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

