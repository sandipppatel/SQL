

CREATE PROCEDURE [dbo].[Usp_SC_IU_EmailToCandidateAttachment]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/21/2022
-- Replica		: usp_IU_EmailToCandidateAttachment
-- Description	: Insert EmailToCandidateAttachment generate EmailToCandidateAttachment
-- =============================================
-- Add the parameters for the stored procedure here		
@ATTACH TT_SC_EmailToCandidateAttachmentType READONLY
,@EmailReceiveFromSvcID int =0
,@EmailStatusID int=0
,@EmailToCandidateID int =0	  
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @myNewPKTable TABLE (myNewPK INT)
		INSERT INTO [dbo].[EmailToCandidateAttachment]
			(
			 [EmailToCandidateID]
			,[AttachmentName]
			,[AttachedDocument]
			,[DocumentExtension]
			,[DocumentType]
			,[CreatedModifiedDate]
			)
		OUTPUT INSERTED.EmailToCandidateAttachmentID INTO @myNewPKTable  
		SELECT @EmailToCandidateID
			,RTRIM(LTRIM(A.AttachmentName))
			,A.AttachedDocument
			,RTRIM(LTRIM(A.DocumentExtension))
			,RTRIM(LTRIM(A.DocumentType))
			,GETDATE()
		FROM  @ATTACH A;
		
		IF @EmailReceiveFromSvcID <> 0 AND @EmailStatusID = 2 and @EmailToCandidateID <> 0 --forward
			BEGIN
				INSERT INTO [dbo].[EmailToCandidateAttachment](EmailToCandidateID,
					AttachmentName,
					AttachedDocument,
					DocumentExtension,
					DocumentType,
					CreatedModifiedDate,
					CompanyID)
				SELECT @EmailToCandidateID,RTRIM(LTRIM(AttachmentName)),AttachedDocument,RTRIM(LTRIM(DocumentExtension)),RTRIM(LTRIM(DocumentType)),getdate(),1
				FROM EmailReceiveFromSvcAttachment WHERE EmailReceiveFromSvcID=@EmailReceiveFromSvcID

			END	 
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

