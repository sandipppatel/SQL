CREATE PROCEDURE [Beta_usp_IU_EmailToNotificationAttachment]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 17-May-2021
-- Description	: Insert EmailToNotificationAttachment generate EmailToNotificationAttachment
-- Parameters	: Exec [Beta_usp_IU_EmailToNotificationAttachment] 
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailNotificationToUserID  INT     = 0,
@AttachmentName      VARCHAR(300)   = NULL,
@AttachedDocument    VARBINARY(MAX) = NULL,
@DocumentExtension VARCHAR(10)    = NULL,
@DocumentType      VARCHAR(100)   = NULL,
@CompanyID           INT            = 1
	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	INSERT INTO [dbo].[EmailToNotificationAttachment](
						 EmailNotificationToUserID
						,AttachmentName
						,AttachedDocument
						,DocumentExtension
						,DocumentType
						,CreatedModifiedDate
						,CompanyID) 
	VALUES(@EmailNotificationToUserID
						,@AttachmentName
						,@AttachedDocument
						,@DocumentExtension
						,@DocumentType
						,GETDATE()
						,@CompanyID
	)
						 
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

