
CREATE PROCEDURE [Usp_Delete_ClientDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete ClientDocument for individual 
	--Parameters	: Exec [Usp_Delete_ClientDocument] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientDocumentIDs VARCHAR(100)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

			DELETE
			FROM ClientDocument
			WHERE ClientDocumentID IN (SELECT ITEM FROM DelimitedSplit8K(@ClientDocumentIDs,','))
		

		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

