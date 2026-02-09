
CREATE PROCEDURE [Beta_Usp_Get_ClientCheckListDocument]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 08-04-2019
	-- Description	: Client Checklist Document for individual CheckListAttachmentID
	--Parameters	: Exec [Beta_Usp_Get_ClientGeneralDocument] @ClientGeneralDocumentID=1
	-- =============================================
	@CheckListAttachmentID INT = 0,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT [CheckListAttachmentID] as ClientGeneralDocumentID
      ,[CheckListProcessTXNID]
      ,[AttachmentName] as FileName
      ,[AttachedDocument] as FileDocument
      ,[DocumentExtension] as FileExtension
      ,[DocumentType] as FileType
      ,[CreatedModifiedDate] as CreatedDate
  FROM [dbo].[CheckListAttachment] WITH (NOLOCK)						
		WHERE CheckListAttachmentID = @CheckListAttachmentID
		AND CompanyID=@CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

