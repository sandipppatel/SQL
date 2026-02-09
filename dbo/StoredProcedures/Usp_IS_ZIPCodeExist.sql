
CREATE PROCEDURE [Usp_IS_ZIPCodeExist]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 22-Jan-16
	-- Description	: ZIPCodeMaster for individual ZIPCodeID
	--Parameters	: Exec [Usp_IS_ZIPCodeExist] @ZIPCodeID=1
	-- =============================================
	@ZIPCode VARCHAR(15)= NULL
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
		WHERE ZIPCode = @ZIPCode
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

