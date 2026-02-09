CREATE PROCEDURE [Usp_Get_ZIPCodeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: ZIPCodeMaster for individual ZIPCodeID
	--Parameters	: Exec [Usp_Get_ZIPCodeMaster] @ZIPCodeID=1
	-- =============================================
	@ZIPCodeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ZM.ZIPCodeID
			  ,ZM.ZIPCode
			  ,ZM.CityID
			  ,ZM.Latitude
			  ,ZM.Longitude
			  ,ZM.Timezone
			  ,ZM.DaylightSaving
			  ,SM.StateID
			  ,CTM.CountryID
		FROM ZIPCodeMaster ZM WITH (NOLOCK)
		INNER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID=ZM.CityID
		INNER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID=SM.StateID
		INNER JOIN CountryMaster CTM WITH (NOLOCK) ON CTM.CountryID=SM.CountryID
		WHERE ZIPCodeID = @ZIPCodeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

