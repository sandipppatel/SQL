
CREATE PROCEDURE [dbo].[Usp_SC_JobSeeker_IU_AwardsAndCertificates]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 SEPT 2022
-- Description	: Insert or Update Certificate
-- =============================================
--Change History 
--Sr.No    date          Name          Discription
--1     05 Dec 2025    Sunil Jadhav  Added Chcek on FileName before IU in CandidateAwardsAndCertificatesDocument to avoid duplication
-- =============================================
@CandidateAwardsAndCertificatesTxnID INT=0
,@CandidateID INT=0
,@CertificateName VARCHAR(200)=NULL
,@IssueDate DATETIME= NULL
,@FileDocument VARBINARY(max) =NULL
,@FileType VARCHAR(255) =NULL
,@FileExtension VARCHAR(10)=NULL
,@FileName VARCHAR(300)=NULL
,@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
IF EXISTS(SELECT 1 FROM CandidateAwardsAndCertificatesTxn WITH(NOLOCK) 
				                   WHERE CandidateID=@CandidateID AND CertificateName=@CertificateName )
	BEGIN
	   SELECT 0
	   RETURN;							   
	END	
		IF(@CandidateID>0)
			BEGIN
				IF (@CandidateAwardsAndCertificatesTxnID=0)
					BEGIN

						INSERT INTO CandidateAwardsAndCertificatesTxn(CandidateID,CertificateName,IssueDate,CompanyID)
						VALUES(@CandidateID,@CertificateName,@IssueDate,@CompanyID)
						SET  @ID=IDENT_CURRENT('CandidateAwardsAndCertificatesTxn')
					END
				ELSe
					BEGIN
						UPDATE CandidateAwardsAndCertificatesTxn
							SET CertificateName=@CertificateName
							,IssueDate=@IssueDate
						WHERE CandidateAwardsAndCertificatesTxnID=@CandidateAwardsAndCertificatesTxnID 
						SET @ID=@CandidateAwardsAndCertificatesTxnID
					END 
   IF(@ID>0 AND @FileName IS NOT NULL ) 
					BEGIN
				IF NOT EXISTS(SELECT 1 FROM CandidateAwardsAndCertificatesDocument WITH(NOLOCK) 
				                   WHERE CandidateAwardsAndCertificatesTxnID=@ID AND [FileName]=@FileName )
							BEGIN
								INSERT INTO CandidateAwardsAndCertificatesDocument(CandidateAwardsAndCertificatesTxnID
									,FileDocument
									,FileType
									,FileExtension
									,FileName)
								VALUES(@ID
									,@FileDocument
									,@FileType
									,@FileExtension
									,@FileName
								)
							END
						ELSE IF EXISTS(SELECT 1 FROM CandidateAwardsAndCertificatesDocument WITH(NOLOCK) 
				                   WHERE CandidateAwardsAndCertificatesTxnID=@ID AND [FileName] <> @FileName )
							BEGIN
								UPDATE CandidateAwardsAndCertificatesDocument
									SET FileDocument=@FileDocument
									,FileType=@FileType
									,FileExtension=@FileExtension
									,FileName=@FileName									
								WHERE CandidateAwardsAndCertificatesTxnID=@ID
							END
					END			
					
			END
		SELECT @ID;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

