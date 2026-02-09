

CREATE PROCEDURE [Beta_usp_GetAll_EmailToCandidate_AttachmentFiles]
-- =============================================
-- Author: Sweta Rana 
-- Create date	: 28-12-2018
-- Description	: Get Attachment Files for EmailToCandidate
-- =============================================
@EmailToCandidateID int =0,
@CompanyID tinyint=1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@EmailToCandidateID <> 0)
                 BEGIN
						IF EXISTS(SELECT 1 From EmailToCandidate WITH(NOLOCK) where EmailToCandidateID=@EmailToCandidateID AND CompanyID = @CompanyID)
						BEGIN
							 SELECT EmailToCandidateAttachmentID,
							 EmailToCandidateID,
							 AttachmentName,
							 AttachedDocument,
							 DocumentExtension,
							 DocumentType,
							 CreatedModifiedDate
							FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
						WHERE ESAT.EmailToCandidateID =@EmailToCandidateID
						and CompanyID=@CompanyID
				END
				ELSE
					BEGIN
						 SELECT EmailToCandidateAttachmentID,
							 EmailToCandidateID,
							 AttachmentName,
							 AttachedDocument,
							 DocumentExtension,
							 DocumentType,
							 CreatedModifiedDate
							FROM ArchiveDBData.Sourcepros.EmailToCandidateAttachment ESAT WITH (NOLOCK)
						WHERE ESAT.EmailToCandidateID =@EmailToCandidateID
						and CompanyID=@CompanyID
					END
           END
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

