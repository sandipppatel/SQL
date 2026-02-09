CREATE PROCEDURE [Beta_usp_IS_ZIPCodeExist_CountryBased]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 24-Feb-2023
	-- Description	: ZIPCodeMaster for individual ZIPCodeID for Country based record
	--Parameters	: Exec [Beta_usp_IS_ZIPCodeExist_CountryBased] @ZIPCodeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ZIPCode VARCHAR(12)= NULL
	,@CountryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ZIPCodeID
			,ZM.ZIPCode
			,ZM.CityID
			,SM.StateID
			,CM.CityName
			,SM.StateName
			,SM.StateShortName
		FROM ZIPCodeMaster ZM WITH (NOLOCK)
			INNER JOIN CityMaster CM WITH (NOLOCK)
				ON CM.CityID=ZM.CityID
			INNER JOIN StateMaster SM WITH (NOLOCK)
				ON CM.StateID=SM.StateID
		WHERE ZIPCode = @ZIPCode and ZM.CompanyID=@CompanyID and SM.CountryID = @CountryID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

