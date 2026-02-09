


CREATE PROCEDURE [Beta_usp_Get_ZIPCodeMasterByCountry]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 23/02/2023
	-- Description	: ZIPCodeMaster for individual ZIPCodeID
	--Parameters	: Exec [Beta_usp_Get_ZIPCodeMasterByCountry] @ZIPCodeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ZIPCodeID INT = 0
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
			  ,SM.StateID
			  ,SM.RegionID
			  ,SM.StateName
			  ,Sm.StateShortName
			  ,Cm.CityID
			  ,CM.CityName

		FROM ZIPCodeMaster ZM WITH (NOLOCK)
		INNER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID=ZM.CityID
		INNER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID=SM.StateID
		INNER JOIN CountryMaster CTM WITH (NOLOCK) ON CTM.CountryID=SM.CountryID
		WHERE ZM.CompanyID=@CompanyID
			AND	ZIPCodeID = @ZIPCodeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

