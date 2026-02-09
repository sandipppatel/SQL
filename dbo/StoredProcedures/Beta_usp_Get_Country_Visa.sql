CREATE PROCEDURE [Beta_usp_Get_Country_Visa]
-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 06-Oct-2022
	-- Description	: Get All Record of dbo.VisaMaster Based on Country
	-- Parameters	: Exec [Beta_usp_Get_Country_Visa] 1

	-- Updated By Sweta 
	 --Dec 2 2022 
	 -- Get the Visa status Based on Country 
-- =============================================
 -- Parameters for VisaMaster table
	@CountryID tinyint=1,
	@CompanyID tinyint=1 -- Added By sweta -- Dec 2 2022 -- Get the Visa status Based on Country 	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  			SELECT 
  				VisaID, 
  				VisaName  				
  			FROM dbo.VisaMaster WITH(NOLOCK)
			WHERE CountryID = @CountryID 
			AND CompanyID=@CompanyID

			UNION

			SELECT 99999 AS VisaID,'Other' AS VisaName

			ORDER BY VisaName ASC					
					
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

