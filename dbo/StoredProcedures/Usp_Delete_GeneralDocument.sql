


CREATE PROCEDURE [Usp_Delete_GeneralDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete ClientDocument for individual 
	--Parameters	: Exec [Usp_Delete_ClientDocument] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@GeneralDocumentsID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			DELETE
			FROM GeneralDocuments 
			WHERE GeneralDocumentsID = @GeneralDocumentsID
		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

