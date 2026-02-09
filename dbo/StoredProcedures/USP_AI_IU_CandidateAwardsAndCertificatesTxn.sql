CREATE PROCEDURE [USP_AI_IU_CandidateAwardsAndCertificatesTxn]
-- =============================================
--		Author : Sunil Jadhav
-- Created date : 08-11-2023
-- Description : Insert/update Candidate Awards And CertificatesTxn
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- =============================================
--DECLARE
@CandidateID INT =0,
@AwardName VARCHAR (250)=NULL,
@IssueDate VARCHAR (250)=NULL,
@CompanyID INT =0
AS
BEGIN
	BEGIN TRY
		 SET NOCOUNT ON;--added to prevent extra result sets from
		
		SELECT @IssueDate =cast (@IssueDate as datetime )

			IF NOT EXISTS (SELECT 1 FROM CandidateAwardsAndCertificatesTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID AND CONTAINS (CertificateName,@AwardName))
				BEGIN
					INSERT INTO CandidateAwardsAndCertificatesTxn
								 (CandidateID,
								  CertificateName,
								  IssueDate,
								  CompanyID					 
								 )
						 VALUES (
								 @CandidateID,
								 @AwardName,
								 @IssueDate,
								 @CompanyID					 			 
							  )
				 END 

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

