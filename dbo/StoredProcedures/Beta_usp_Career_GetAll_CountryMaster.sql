CREATE PROCEDURE [Beta_usp_Career_GetAll_CountryMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-08-2022	
	-- Description	: Get All Record of dbo.CountryMaster
	-- Parameters	: Exec [Beta_usp_GetAll_CareerCountryMaster] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for CountryMaster Table
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CountryID
			,CountryName
			,CountryShortName
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.CountryMaster WITH (NOLOCK)
		--WHERE CountryID != 7

		ORDER BY CountryName ASC			

		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

