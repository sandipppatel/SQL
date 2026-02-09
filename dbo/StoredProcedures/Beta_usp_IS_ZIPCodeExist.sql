


CREATE PROCEDURE [Beta_usp_IS_ZIPCodeExist]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: ZIPCodeMaster for individual ZIPCodeID
	--Parameters	: Exec [Usp_IS_ZIPCodeExist] @ZIPCodeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ZIPCode VARCHAR(12)= NULL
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
		WHERE ZIPCode = @ZIPCode and ZM.CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

