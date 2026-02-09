
CREATE PROCEDURE [Usp_Get_ClientGeneralDocument]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 31-Aug-2017
	-- Description	: Client General Document for individual ClientGeneralDocumentID
	--Parameters	: Exec [Usp_Get_ClientGeneralDocument] @ClientGeneralDocumentID=1
	-- =============================================
	@ClientGeneralDocumentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientGeneralDocumentID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID
					,UserName = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientGeneralDocument.CreatedBy)
					,CreatedDate					
		FROM ClientGeneralDocument WITH (NOLOCK)
		WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID

		SELECT Highlight 
		FROM ClientGeneralDocumentHighlight WITH (NOLOCK)
		WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

