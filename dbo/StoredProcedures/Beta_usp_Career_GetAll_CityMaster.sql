CREATE PROCEDURE  [Beta_usp_Career_GetAll_CityMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 07-SEPT-2022	
	-- Description	: Get All Record of dbo.CityMaster
	-- Parameters	: Exec [Beta_usp_Career_GetAll_CityMaster] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for CountryMaster Table
	@CountryID INT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT cm.CityID
			,cm.CityName			
		FROM CityMaster cm WITH (NOLOCK)
		WHERE CompanyID = @CountryID
		ORDER BY CityName ASC
		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

