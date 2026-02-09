
CREATE PROCEDURE [dbo].[usp_IU_EmailToCandidateAttachment]
-- =============================================
-- Author		: Nikita
-- Create date	: 25-09-2015
-- Description	: Insert EmailToCandidateAttachment generate EmailToCandidateAttachment
-- Parameters	: Exec [usp_IU_EmailToCandidateAttachment] 
-- =============================================
-- Add the parameters for the stored procedure here		
		@ATTACH EmailToCandidateAttachmentType READONLY
		,@EmailReceiveFromSvcID int =0
		,@EmailStatusID int=0
		,@EmailToCandidateID int =0
	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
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
          )  OUTPUT INSERTED.EmailToCandidateAttachmentID INTO @myNewPKTable  
      SELECT @EmailToCandidateID
			,RTRIM(LTRIM(A.AttachmentName))
			,A.AttachedDocument
			,RTRIM(LTRIM(A.DocumentExtension))
			,RTRIM(LTRIM(A.DocumentType))
			,GETDATE()
		FROM  @ATTACH A;


	 IF @EmailReceiveFromSvcID <> 0 AND @EmailStatusID = 2 and @EmailToCandidateID <> 0 --forward
		BEGIN
			INSERT INTO [dbo].[EmailToCandidateAttachment]
			 (EmailToCandidateID,
				AttachmentName,
				AttachedDocument,
				DocumentExtension,
				DocumentType,
				CreatedModifiedDate)
				SELECT @EmailToCandidateID,
					   RTRIM(LTRIM(AttachmentName)),
					   AttachedDocument,
					   RTRIM(LTRIM(DocumentExtension)),
					   RTRIM(LTRIM(DocumentType)),
					   getdate()
			 FROM EmailReceiveFromSvcAttachment WHERE EmailReceiveFromSvcID=@EmailReceiveFromSvcID

		END	 
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

