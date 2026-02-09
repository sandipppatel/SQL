
CREATE PROCEDURE [USP_SC_GetAll_CurrencyMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Get all currency master list
-- EXEC USP_SC_GetAll_CurrencyMaster 1

-- Revised History:
--  Name : Sunil Patel
--	Date : 05/03/2022
--	DESC : Fix issue of filter country

-- =============================================
-- Add the parameters for the stored procedure here
@CountryId AS INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		SELECT
			CM.CurrencyID		   
		   ,CM.Code		   
		FROM CurrencyMaster CM WITH (NOLOCK)
		WHERE CM.CountryID = (CASE WHEN  @CountryId= 0 THEN CM.CountryID ELSE  @CountryId END)
		AND CM.IsActive = 1		
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

