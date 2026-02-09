CREATE PROCEDURE [Beta_Usp_Delete_GeneralDocument]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 05-03-2019
	-- Description	: Delete GeneralDocument for individual 
	--Parameters	: Exec [Beta_Usp_Delete_GeneralDocument] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@GeneralDocumentsID INT = 0
	,@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			DELETE
			FROM GeneralDocuments 
			WHERE GeneralDocumentsID = @GeneralDocumentsID
			AND CompanyID = @CompanyID
		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

