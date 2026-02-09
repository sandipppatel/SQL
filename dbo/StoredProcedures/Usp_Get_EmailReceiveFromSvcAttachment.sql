-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get [Usp_Get_EmailReceiveFromSvcAttachment]
-- Parameters	:	Exec [Usp_Get_EmailReceiveFromSvcAttachment]  1
-- =============================================
CREATE PROCEDURE [Usp_Get_EmailReceiveFromSvcAttachment]
	@EmailReceiveFromSvcAttachmentID INT=null	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	
	select EmailReceiveFromSvcAttachmentID
		,EmailReceiveFromSvcID
		,AttachmentName
		,AttachedDocument
		,DocumentExtension
		,DocumentType
		,CreatedModifiedDate 
			FROM EmailReceiveFromSvcAttachment WITH(NOLOCK)
		 WHERE EmailReceiveFromSvcAttachmentID=@EmailReceiveFromSvcAttachmentID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

