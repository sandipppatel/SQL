CREATE PROCEDURE [usp_IU_InvoiceGeneratePDFFile]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 25-March-2021
-- Description	: Insert Invoice Generate PDF
-- Parameters	: Exec [usp_IU_InvoiceGeneratePDF]
-- =============================================
-- Add the parameters for the stored procedure here		
	@InvoicePDFID int = 0,
	@AttachmentName varchar(300)  = NULL,
	@AttachedDocument varbinary(max) = NULL,
	@AttachmentExtension varchar(10) = NULL,
	@AttachmentType varchar(255) = NULL

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	BEGIN TRANSACTION;
	 
	   IF @InvoicePDFID <> 0 
		  BEGIN
			 INSERT INTO [dbo].[InvoicePDFGenerateAttachment]
					  (InvoicePDFID
						,AttachmentName
						,AttachedDocument
						,AttachmentExtension
						,AttachmentType)
				 VALUES
					  (@InvoicePDFID
					  ,@AttachmentName
					  ,@AttachedDocument
					  ,@AttachmentExtension
					  ,@AttachmentType
					  )			 
		  END

	COMMIT TRANSACTION;   
	
	END TRY       
		  BEGIN CATCH
			 IF @@TRANCOUNT > 0 
				BEGIN
				    ROLLBACK TRANSACTION;
				END 
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

/****** Object:  StoredProcedure [dbo].[usp_IU_ClientAmendment]    Script Date: 11/9/2017 1:44:23 AM ******/
SET ANSI_NULLS ON

GO

