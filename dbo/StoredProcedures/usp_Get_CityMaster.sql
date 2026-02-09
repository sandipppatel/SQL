CREATE PROCEDURE [usp_Get_CityMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: CityMaster for individual CityID
	--Parameters	: Exec [Usp_Get_CityMaster] @CityID=1
	-- =============================================
	@CityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CityID
			,CityName
			,StateID
		FROM CityMaster
		WHERE CityID = @CityID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

