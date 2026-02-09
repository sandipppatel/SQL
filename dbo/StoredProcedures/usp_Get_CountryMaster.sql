CREATE PROCEDURE [usp_Get_CountryMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.CountryMaster
-- Parameters	: Exec [usp_Get_CountryMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for CountryMaster Table
 @CountryID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				CountryID, 
  				CountryName,
  				CountryShortName
  		FROM dbo.CountryMaster WITH(NOLOCK)
  		WHERE CountryID= @CountryID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

