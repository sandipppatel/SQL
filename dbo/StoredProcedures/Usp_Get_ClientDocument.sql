CREATE PROCEDURE [Usp_Get_ClientDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: ClientDocument for individual ClientDocumentID
	--Parameters	: Exec [Usp_Get_ClientDocument] @ClientDocumentID=1
	-- =============================================
	@ClientDocumentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDocumentID
			,FileDocument
			,FileType
			,FileExtension
			,FileName
			,DocumentType
			,ContractTypeID
			,Description
			,ClientID
		FROM ClientDocument WITH (NOLOCK)
		WHERE ClientDocumentID = @ClientDocumentID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

