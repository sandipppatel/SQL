



CREATE PROCEDURE [Beta_usp_Get_StateMasterByCountry]
-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 23/02/2023
	-- Description	: Get Single Record of dbo.StateMaster
	-- Parameters	: Exec [Beta_usp_Get_StateMasterByCountry]  1,12
-- =============================================
 -- Parameters for StateMaster table
	@CompanyID tinyint=1
	,@StateID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SM.StateID, 
  				SM.StateName,
  				SM.StateShortName,
  				SM.CountryID,
				SM.RegionID
  				--,CM.CountryName,
  				--,CM.CountryShortName
  		FROM dbo.StateMaster SM WITH(NOLOCK)
  			INNER JOIN dbo.CountryMaster CM WITH(NOLOCK) 
  				ON	SM.CountryID = CM.CountryID
			INNER JOIN dbo.RegionMaster RM WITH(NOLOCK) 
  				ON	SM.RegionID = RM.RegionID
  		WHERE SM.CompanyID=@CompanyID
			AND	 StateID= @StateID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

