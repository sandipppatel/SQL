-- =============================================
-- Author:		Prem
-- Create date: 21-04-2025
-- Description:Insert EmailReceiveFromSvc Attachment 
-- 	Parameters	:	Exec [USP_SC_Service_InsertEmailReceiveFromSvcAttachment_PA]
-- =============================================
CREATE PROCEDURE [dbo].[USP_SC_Service_InsertEmailReceiveFromSvcAttachment_PA]
	-- Add the parameters for the stored procedure here		
	 @EmailReceiveFromSvcID INT = 0
	 ,@AttachmentName VARCHAR(300) = NULL
		 ,@AttachedDocument VarChar(MAX) = NULL
	 ,@DocumentExtension VARCHAR(10) = NULL
	 ,@DocumentType VARCHAR(255) = NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		Declare @AttachmentDocVinary VarBinary(Max)
		Set @AttachmentDocVinary = CAST(@AttachedDocument AS xml).value('xs:base64Binary(.)', 'varbinary(max)')
		IF(@EmailReceiveFromSvcID<>0)
			BEGIN
				INSERT INTO [dbo].[EmailReceiveFromSvcAttachment]
				( 
				[EmailReceiveFromSvcID]
				,[AttachmentName]
				,[AttachedDocument]
				,[DocumentExtension]
				,[DocumentType]
				,[CreatedModifiedDate]
				)  
				VALUES 
				(            
				@EmailReceiveFromSvcID 
				,@AttachmentName
				,@AttachmentDocVinary
				,@DocumentExtension
				,@DocumentType
				,GETDATE()
				) 				
			END
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

