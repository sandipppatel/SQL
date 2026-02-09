


CREATE PROCEDURE [Beta_usp_Get_CountryMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.CountryMaster
	-- Parameters	: Exec [usp_Get_CountryMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for CountryMaster Table
 @CompanyID tinyint=1
	,@CountryID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				CountryID, 
  				CountryName,
  				CountryShortName
  		FROM dbo.CountryMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 CountryID= @CountryID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

