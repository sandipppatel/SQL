


CREATE PROCEDURE [Beta_usp_Get_CityMasterByCountry]
	-- Author		: Kruti Tur
	-- Create date	: 23-02-2023
	-- Description	: CityMaster for individual CityID ByID for Country COnfig
	--Parameters	: Exec [Usp_Get_CityMaster] @CityID=1
	-- =============================================
	@CompanyID tinyint=1
	,@CityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CityID
			,CityName
			,StateID
		FROM CityMaster
		WHERE CompanyID=@CompanyID
			AND	 CityID = @CityID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

