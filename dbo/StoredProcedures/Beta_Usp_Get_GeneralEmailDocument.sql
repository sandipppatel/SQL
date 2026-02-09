CREATE PROCEDURE [Beta_Usp_Get_GeneralEmailDocument]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 10 Aug 2023
	-- Description	: Email  Document for individual ClientGeneralDocumentID
	-- =============================================
	@GeneralAttachmentDocumentID INT = 0,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT GeneralAttachmentDocumentID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID
					--,UserName = (SELECT TOP 1 DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientGeneralDocument.CreatedBy)
					,CreatedDate					
		FROM GeneralAttachmentDocument GD WITH (NOLOCK)
		WHERE GeneralAttachmentDocumentID = @GeneralAttachmentDocumentID
		AND CompanyID=@CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

