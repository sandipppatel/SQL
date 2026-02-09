


CREATE PROCEDURE [Usp_Get_ClientAmendmentDocument]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 09-Nov-2017
	-- Description	: Client Amendment Document for individual ClientAmendmentDocumentID
	--Parameters	: Exec [Usp_Get_ClientAmendmentDocument] @ClientAmendmentDocumentID=1
	-- =============================================
	@ClientAmendmentDocumentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientAmendmentDocumentID
					,DocumentContent
					,DocumentType
					,DocumentExtension
					,DocumentName					
		FROM ClientAmendmentDocument WITH (NOLOCK)
		WHERE ClientAmendmentDocumentID = @ClientAmendmentDocumentID
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

