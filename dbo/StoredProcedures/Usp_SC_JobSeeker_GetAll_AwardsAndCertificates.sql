


CREATE PROCEDURE [Usp_SC_JobSeeker_GetAll_AwardsAndCertificates]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-09-2022
-- Description:	Get All AwardsAndCertificates
-- EXEC Usp_SC_JobSeeker_GetAll_AwardsAndCertificates 9396
-- =============================================
@CandidateID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
		 	CA.CandidateAwardsAndCertificatesTxnID,
		 	CA.CandidateID,
		 	CA.CertificateName,
		 	CA.IssueDate,
		 	CAD.CandidateAwardsAndCertificatesDocumentID
		 FROM CandidateAwardsAndCertificatesTxn CA WITH(NOLOCK)
		 LEFT JOIN CandidateAwardsAndCertificatesDocument CAD WITH(NOLOCK)
		 	ON CAD.CandidateAwardsAndCertificatesTxnID = CA.CandidateAwardsAndCertificatesTxnID
		 WHERE CA.CandidateID = @CandidateID
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

