



CREATE PROCEDURE [Beta_usp_Get_VisaMasterByCountry]
-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 02-03-2023
	-- Description	: Get Single Record of dbo.VisaMaster
	-- Parameters	: Exec [usp_Get_VisaMasterByCountry]  1
-- =============================================
 -- Parameters for VisaMaster table
	@CompanyID tinyint=1
	,@VisaID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				VisaID, 
  				VisaName,
				CM.CountryID,
				CM.CountryName
  		FROM dbo.VisaMaster VM WITH(NOLOCK)
			INNER JOIN CountryMaster CM WITH(NOLOCK) ON CM.CountryID = VM.CountryID
  		WHERE VM.CompanyID = @CompanyID
			AND	VisaID= @VisaID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

