CREATE PROCEDURE [Usp_Delete_ClientHiringDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- Description	: Delete ClientHiringDocument for individual 
	-- Parameters	: Exec [usp_Delete_ClientHiringDocument] @ClientHiringDocumentID=0
	-- =============================================
	@ClientHiringDocumentID INT = 0
	,@EmploymentOATXNID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(Select 1 FROM ClientHiringDocument WHERE ClientHiringDocumentID = @ClientHiringDocumentID)
		BEGIN
			DELETE FROM ClientHiringDocument
				WHERE ClientHiringDocumentID = @ClientHiringDocumentID
		END
		EXEC Usp_ClientHiringDocumentByEmployees @EmploymentOATXNID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

