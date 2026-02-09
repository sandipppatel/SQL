

CREATE PROCEDURE [Beta_usp_Delete_CompanyLogo]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: Delete CompanyLogo for individual 
	--Parameters	: Exec [Usp_Delete_CompanyLogo] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyLogoID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CompanyLogo WITH (NOLOCK)
				WHERE CompanyLogoID = @CompanyLogoID
				)
		BEGIN
			DELETE
			FROM CompanyLogo
			WHERE CompanyLogoID = @CompanyLogoID

			SET @ID = @CompanyLogoID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

