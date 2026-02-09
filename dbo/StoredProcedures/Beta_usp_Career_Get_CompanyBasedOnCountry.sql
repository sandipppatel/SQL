CREATE PROCEDURE  [Beta_usp_Career_Get_CompanyBasedOnCountry]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 10-SEPT-2022	
	-- Description	: Get Company Based On Country
	-- Parameters	: Exec [Beta_usp_Career_Get_CompanyBasedOnCountry] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for CountryMaster Table
	@CountryId INT = 0,
	@ReqID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@CountryId > 0)
		BEGIN
			SELECT CompanyID
			FROM dbo.CountryMaster WITH (NOLOCK)
			WHERE CountryID = @CountryId
		END
		ELSE IF(@ReqID > 0 )
		BEGIN
			SELECT CompanyID
			FROM dbo.RequirementMaster WITH (NOLOCK)
			WHERE RequirementID = @ReqID
		END
		ELSE
		BEGIN
			SELECT 1
		END
		

		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

