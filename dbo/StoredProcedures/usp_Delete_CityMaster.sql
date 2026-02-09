CREATE PROCEDURE [usp_Delete_CityMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Delete CityMaster for individual 
	--Parameters	: Exec [Usp_Delete_CityMaster] @CityID = 1
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CityMaster
				WHERE CityID = @CityID
				)
		BEGIN
			DELETE
			FROM CityMaster
			WHERE CityID = @CityID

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

