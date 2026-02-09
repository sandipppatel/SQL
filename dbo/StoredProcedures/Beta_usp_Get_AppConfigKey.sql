


CREATE PROCEDURE [Beta_usp_Get_AppConfigKey]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 21-01-2016
	-- Description	: AppConfig for individual Key	
	-- =============================================
	@KeyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT KeyID
			,KeyText
			,KeyValue
			,CompanyID
			,Description
		FROM AppConfig WITH (NOLOCK)
		WHERE KeyID = @KeyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

