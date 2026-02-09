CREATE PROCEDURE [Usp_Get_EmailToVendorAttachment]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 19-Jan-16
	-- Description	: EmailToVendorAttachment for individual EmailToVendorAttachmentID
	--Parameters	: Exec [Usp_Get_EmailToVendorAttachment] @EmailToVendorAttachmentID=1
	-- =============================================
	@EmailToVendorAttachmentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT EmailToVendorAttachmentID
			,EmailToVendorID
			,AttachmentName
			,AttachedDocument
			,DocumentExtension
			,DocumentType
			,CreatedModifiedDate
		FROM EmailToVendorAttachment WITH (NOLOCK)
		WHERE EmailToVendorAttachmentID = @EmailToVendorAttachmentID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

