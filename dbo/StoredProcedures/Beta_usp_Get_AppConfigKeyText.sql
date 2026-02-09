CREATE PROCEDURE [Beta_usp_Get_AppConfigKeyText]
	-- =============================================
	-- Author: Kruti tur
	-- Create date	: 19-09-2022
	-- Description	: AppConfig for individual Key Text
	-- =============================================
	@CompanyID INT = 0
	,@KeyText VARCHAR(250) = NUll
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT KeyID
			,KeyText
			,KeyValue
			,CompanyID
		FROM AppConfig WITH (NOLOCK)
		WHERE KeyText = @KeyText and CompanyID = @CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

