

CREATE PROCEDURE  [Usp_SC_JobSeeker_Delete_AwardsAndCertificates]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 SEPT 2022
-- Description	: Delete Certificate
-- =============================================
@CandidateAwardsAndCertificatesTxnID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		DELETE FROM CandidateAwardsAndCertificatesDocument WHERE CandidateAwardsAndCertificatesTxnID=@CandidateAwardsAndCertificatesTxnID
		DELETE FROM CandidateAwardsAndCertificatesTxn WHERE CandidateAwardsAndCertificatesTxnID=@CandidateAwardsAndCertificatesTxnID
		SELECT @CandidateAwardsAndCertificatesTxnID;			
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

