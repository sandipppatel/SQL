


CREATE PROCEDURE [Beta_usp_Get_CurrencyMaster]
-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 10-Oct-2022
	-- Description	: Get Single Record of dbo.CurrencyMaster
	-- Parameters	: Exec [usp_Get_CountryMaster] 
						/*Parameters will pass soon*/
						--Added new value for symbol on 13 Feb 2023
-- =============================================
 -- Parameters for CountryMaster Table
 @CountryID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				CurrencyID
				,CountryID
				,Name
				,Code
				,IsActive
				,CurrencySymbol
				,UniqueIdentificationLable
				,ZipCodeLable
  		FROM dbo.CurrencyMaster WITH(NOLOCK)
  		WHERE CountryID= @CountryID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

