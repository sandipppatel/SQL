

CREATE PROCEDURE [Beta_Usp_Get_EmailToCandidateAttachment]
-- =============================================
-- Author:		Sweta Rana
-- Create date: 21-11-2018
-- Description: Get Email Attachment
-- Parameters	:	Exec [Beta_Usp_Get_EmailToCandidateAttachment]  1
-- =============================================
	@EmailToCandidateAttachmentID INT =0
	,@CompanyID TinyINT = 0
	,@EmailToCandidateID INT=0
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	IF EXISTS(SELECT 1 From EmailToCandidate WITH(NOLOCK) where EmailToCandidateID=@EmailToCandidateID AND CompanyID=@CompanyID)
	BEGIN
		SELECT	EmailToCandidateAttachmentID
			,[EmailToCandidateID]
			,[AttachmentName]
			,[AttachedDocument]
			,[DocumentExtension]
			,[DocumentType]
			,[CreatedModifiedDate]
			FROM [EmailToCandidateAttachment] WITH(NOLOCK)
      		WHERE EmailToCandidateAttachmentID=@EmailToCandidateAttachmentID
				AND CompanyID = @CompanyID
				AND EmailToCandidateID=@EmailToCandidateID
		END
		ELSE
			BEGIN
			SELECT	EmailToCandidateAttachmentID
			,[EmailToCandidateID]
			,[AttachmentName]
			,[AttachedDocument]
			,[DocumentExtension]
			,[DocumentType]
			,[CreatedModifiedDate]
			FROM ArchiveDBData.Sourcepros.EmailToCandidateAttachment WITH(NOLOCK)
      		WHERE EmailToCandidateAttachmentID=@EmailToCandidateAttachmentID
				AND CompanyID = @CompanyID
				AND EmailToCandidateID=@EmailToCandidateID
			END

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

