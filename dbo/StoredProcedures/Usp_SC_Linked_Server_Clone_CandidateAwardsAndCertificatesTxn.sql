


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateAwardsAndCertificatesTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CC_LinkID UNIQUEIDENTIFIER = NULL,
@CC_CertificateName varchar(250)=NULL,
@CC_IssueDate DATETIME= NULL,
@CC_FLInkID UNIQUEIDENTIFIER = NULL,
@CC_FileDocument VARBINARY(MAX) = NULL,
@CC_FileType VARCHAR(255) = NULL,
@CC_FileExtension VARCHAR(10) = NULL,  
@CC_FileName VARCHAR(300) = NULL,
@CompanyID INT =1
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		
		DECLARE @ID INT=0
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		-- ================================================================================
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CC_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM CandidateAwardsAndCertificatesTxn WITH (NOLOCK)
							WHERE LinkID = @CC_LinkID)
							BEGIN
								INSERT INTO CandidateAwardsAndCertificatesTxn (CandidateID,CertificateName,IssueDate,CompanyID,LinkID)
								VALUES (@CandidateID,@CC_CertificateName,@CC_IssueDate,@CompanyID,@CC_LinkID );
								SET @ID=IDENT_CURRENT('CandidateAwardsAndCertificatesTxn')
							END;
						ELSE					
							BEGIN
								UPDATE CandidateAwardsAndCertificatesTxn
								SET CertificateName = @CC_CertificateName	
									,IssueDate= @CC_IssueDate	
									,LinkID= @CC_LinkID	
								WHERE LinkID = @CC_LinkID
								SELECT @ID=CandidateAwardsAndCertificatesTxnID
								FROM CandidateAwardsAndCertificatesTxn WITH(NOLOCK)
									WHERE LinkID = @CC_LinkID
							END;
						IF (@CC_FLInkID IS NOT NULL AND @ID>0)
							BEGIN
								IF NOT EXISTS (SELECT 1
									FROM CandidateAwardsAndCertificatesDocument WITH (NOLOCK)
									WHERE LinkID = @CC_FLInkID)
									BEGIN
										INSERT INTO CandidateAwardsAndCertificatesDocument
											(CandidateAwardsAndCertificatesTxnID
											,FileDocument
											,FileType
											,FileExtension
											,FileName
											,LinkID)
										VALUES (@ID
												,@CC_FileDocument
												,@CC_FileType
												,@CC_FileExtension
												,@CC_FileName
												,@CC_FLInkID
												);
									END
								ELSE
									BEGIN
										UPDATE CandidateAwardsAndCertificatesDocument
											SET CandidateAwardsAndCertificatesTxnID=@id
											,FileDocument=@CC_FileDocument
											,FileType=@CC_FileType
											,FileExtension=@CC_FileExtension
											,FileName=@CC_FileName
										WHERE LinkID=@CC_FLInkID
									END
							END
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

