

CREATE PROCEDURE  [Usp_SC_JobSeeker_Get_AwardsAndCertificate_Document]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-09-2022
-- Description:	Get Document for AwardsAndCertificate
-- EXEC Usp_SC_JobSeeker_Get_AwardsAndCertificate_Document 1, 9346
-- =============================================
@CandidateAwardsAndCertificatesTxnID AS INT = 0,
@CandidateID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
		 	TOP 1
		 	CAD.CandidateAwardsAndCertificatesDocumentID,
		 	CAD.CandidateAwardsAndCertificatesTxnID,
		 	CAD.FileDocument,
		 	CAD.FileType,
		 	CAD.FileExtension,
		 	CAD.FileName
		 FROM CandidateAwardsAndCertificatesDocument CAD WITH(NOLOCK)
		 INNER JOIN CandidateAwardsAndCertificatesTxn CA WITH(NOLOCK) 
			ON CA.CandidateAwardsAndCertificatesTxnID = CAD.CandidateAwardsAndCertificatesTxnID
		 WHERE CAD.CandidateAwardsAndCertificatesTxnID = @CandidateAwardsAndCertificatesTxnID
			AND CA.CandidateID = @CandidateID
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

