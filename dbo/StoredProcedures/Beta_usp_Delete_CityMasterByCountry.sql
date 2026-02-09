


CREATE PROCEDURE [Beta_usp_Delete_CityMasterByCountry]
	-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 24-02-2023
	-- Description	: Delete CityMaster for individual 
	--Parameters	: Exec [Usp_Delete_CityMasterByCountry] @CityID = 1
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@CityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		IF EXISTS (
				SELECT 1
				FROM CityMaster
				WHERE CityID = @CityID AND CompanyID=@CompanyID
				and (select count(*) from ZIPCodeMaster where CityID = @CityID) = 0
				)
		BEGIN
			DELETE
			FROM CityMaster
			WHERE CityID = @CityID AND CompanyID=@CompanyID

			SET @ID = @CityID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

