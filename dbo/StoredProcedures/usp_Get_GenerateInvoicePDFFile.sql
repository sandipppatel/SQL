CREATE PROCEDURE [usp_Get_GenerateInvoicePDFFile] 
/*
Author		:	Shailesh Desai
Created ON.	:	30/March/2021
Description :	usp_Get_SubmissionResume
Parameter	:	exec [usp_Get_GenerateInvoicePDFFile]
					--Will provide you param soon   
*/ 
 @InvoicePDFID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON		

			SELECT InvoicePDFAttachmentID
					,InvoicePDFID
					,AttachmentName
					,AttachedDocument
					,AttachmentExtension
					,AttachmentType 
			FROM InvoicePDFGenerateAttachment WITH(NOLOCK)
			WHERE InvoicePDFID = @InvoicePDFID

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

